"""V0016A exchange diagnosis: inspect both writers and isolate Harbour reads.
Keeps the original acceptance check intact. No changes to production data.
"""
import argparse
import os
import shutil
import struct
import subprocess
import tempfile
from pathlib import Path

from check_v0016a import rows
from check_b08_b09_v0013 import ntx_entries

HERE = Path(__file__).resolve().parent
EXPECTED = "2 1 .T. .T. 1 4 .T. 2 .T."
CASES = [
    ("NTX", "live", "2 1 .T. .T."),
    ("NTX", "slice", "1 4 .T."),
    ("NTX", "exact", "2 .T."),
    ("CDX", "ALIVE", "2 1 .T. .T."),
    ("CDX", "BSLICE", "1 4 .T."),
    ("CDX", "CEXACT", "2 .T."),
]


def u16(b, at):
    return struct.unpack_from("<H", b, at)[0]


def u32(b, at):
    return struct.unpack_from("<I", b, at)[0]


def cdx_leaf(raw, offset, width):
    """Independent decoder for the small, single-page fixture."""
    if offset % 512 or offset + 512 > len(raw):
        raise ValueError(f"invalid page offset {offset}")
    page = raw[offset:offset + 512]
    if not u16(page, 0) & 2:
        raise ValueError("not a leaf page")
    count = u16(page, 2)
    rb, db, tb, size = page[20:24]
    if not (1 <= size <= 6 and rb + db + tb == size * 8):
        raise ValueError("invalid leaf metadata")
    end = 512
    previous = b""
    out = []
    for i in range(count):
        start = 24 + i * size
        packed = int.from_bytes(page[start:start + size], "little")
        rec = packed & ((1 << rb) - 1)
        dup = (packed >> rb) & ((1 << db) - 1)
        trail = (packed >> (rb + db)) & ((1 << tb) - 1)
        if dup > len(previous) or dup + trail > width:
            raise ValueError("invalid key compression")
        length = width - dup - trail
        end -= length
        if end < 24 + count * size:
            raise ValueError("overlapping keys")
        previous = previous[:dup] + page[end:end + length] + b" " * trail
        out.append((rec, previous))
    return out


def report(folder, producer):
    print(f"=== DISK {producer} ===", flush=True)
    for name in ("live", "slice", "exact"):
        raw = (folder / (name + ".ntx")).read_bytes()
        print("NTX", name, "size", len(raw), "signature", raw[:2].hex(),
              "width", u16(raw, 14), "options", raw[278:282].hex(),
              "KEY", repr(raw[22:278].split(b"\0", 1)[0]),
              "FOR", repr(raw[282:538].split(b"\0", 1)[0]), flush=True)
        try:
            print("  ENTRIES", ntx_entries(raw), flush=True)
        except Exception as e:
            print("  DECODE ERROR", repr(e), flush=True)
    raw = (folder / "cdx.cdx").read_bytes()
    print("CDX", "size", len(raw), "header", raw[:24].hex(),
          "DBF flags", (folder / "cdx.dbf").read_bytes()[28:30].hex(), flush=True)
    try:
        for header, tag in cdx_leaf(raw, u32(raw, 0), 10):
            if header % 512 or header + 1024 > len(raw):
                raise ValueError(f"invalid tag header {header}")
            kl, fl = u16(raw, header + 510), u16(raw, header + 506)
            area = raw[header + 512:header + 1024]
            print("CDX", tag, "header", header, "width", u16(raw, header + 12),
                  "options", raw[header+14:header+16].hex(),
                  "expr layout", raw[header+502:header+512].hex(),
                  "KEY", repr(area[:kl]), "FOR", repr(area[kl:kl+fl]), flush=True)
            print("  ENTRIES", cdx_leaf(raw, u32(raw, header), u16(raw, header+12)), flush=True)
    except Exception as e:
        print("  DECODE ERROR", repr(e), flush=True)


def as_text(value):
    if isinstance(value, bytes):
        return value.decode(errors="replace")
    return value or ""


def execute(exe, folder, label, args=()):
    print("=== RUN", label, "===", flush=True)
    try:
        q = subprocess.run([str(exe), *args], cwd=folder, capture_output=True,
                           timeout=12)
    except subprocess.TimeoutExpired as e:
        print("TIMEOUT", label, "STDOUT", repr(as_text(e.stdout)),
              "STDERR", repr(as_text(e.stderr)), flush=True)
        return None
    stdout, stderr = as_text(q.stdout), as_text(q.stderr)
    if stdout:
        print(stdout.strip(), flush=True)
    if stderr:
        print("STDERR", stderr.strip(), flush=True)
    print("EXIT", q.returncode, flush=True)
    if q.returncode != 0 or stderr:
        return None
    return stdout


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", type=Path, required=True)
    p.add_argument("--hbmk2", type=Path, required=True)
    a = p.parse_args()
    hbc, hbmk = a.compiler.resolve(), a.hbmk2.resolve()
    ext = ".exe" if os.name == "nt" else ""
    target = "windows" if os.name == "nt" else "linux"
    with tempfile.TemporaryDirectory(prefix="hr16a-diagnose-") as temp:
        root = Path(temp)
        build = root / "build"
        build.mkdir()

        def compile_prg(name, engine):
            src = build / (name + ".prg")
            if not src.exists():
                shutil.copyfile(HERE / src.name, src)
            exe = build / (engine + "_" + name + ext)
            cmd = ([str(hbc), str(src), str(exe), "--target=" + target]
                   if engine == "native" else
                   [str(hbmk), str(src), "-gtstd", "-o" + str(exe)])
            subprocess.run(cmd, cwd=build, check=True, timeout=180)
            return exe

        # Build both known producers and the two independent consumers once.
        folders = {}
        failures = []
        for producer in ("native", "harbour"):
            d = root / producer
            d.mkdir()
            for driver in ("ntx", "cdx"):
                (d / (driver + ".dbf")).write_bytes(rows())
            maker = compile_prg("b08_v0016a_make", producer)
            if execute(maker, d, producer + " make") is None:
                failures.append(producer + " make")
                continue
            folders[producer] = d
            report(d, producer)

        native_reader = compile_prg("b08_v0016a_read", "native")
        oracle_reader = compile_prg("b08_v0016a_probe", "harbour")
        for producer, folder in folders.items():
            label = producer + " -> native"
            output = execute(native_reader, folder, label)
            if output is not None and " ".join(output.split()) == EXPECTED + " " + EXPECTED:
                print("PASS", label, flush=True)
            else:
                failures.append(label)
            for rdd, order, expected in CASES:
                label = producer + " -> harbour " + rdd + " " + order
                output = execute(oracle_reader, folder, label, (rdd, order))
                results = " ".join(" ".join(line.split()[1:])
                                   for line in (output or "").splitlines()
                                   if line.strip().startswith("RESULT "))
                if output is not None and results == expected and "TRACE DONE" in output:
                    print("PASS", label, flush=True)
                else:
                    print("FAIL", label, "results", repr(results),
                          "expected", repr(expected), flush=True)
                    failures.append(label)
        print("=== SUMMARY ===", flush=True)
        if failures:
            for label in failures:
                print("FAIL", label, flush=True)
            return 1
        print("PASS all diagnostic exchanges", flush=True)
        return 0


if __name__ == "__main__":
    raise SystemExit(main())
