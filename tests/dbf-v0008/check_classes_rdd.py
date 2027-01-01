"""Run the same TDBFTable class against native, Harbour static and DLL RDDs."""
import argparse
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FIX = ROOT / "tests" / "gui-native"
SAMPLES = ("products_v3.dbf", "products_edit_v4.dbf")
INDEX_SAMPLES = ("ixwrite.dbf", "ixwrite.ntx", "ixw_cdx.dbf", "ixw_tag.cdx")
CASES = {
    "classes_table": ".T. .T. 3 2 PRODUCTO C 20 0 3 2 002 1 .T. .F. 1",
    "classes_table_index": ".T. .T. .T. 3 .T. .T. 7 .T. .F. .T. .T. .T. .T. .T. 5 .T. .T.",
    "classes_table_createindex": ".T. .T. .T. created.ntx 3 .T. 1 .T. .F. .T. .T. .T. 3 .T. 2 .T.",
    "classes_table_createcdx": ".T. .T. .T. created.cdx 3 .T. 1 .T. .F. .T. .T. .T. 3 .T. 2 .T.",
    "classes_table_readcreatedcdx": ".T. 3 .T. 1 .T. 2 .F. .T.",
    "classes_table_structcdx": ".T. .T. 1 4 .T. 4 .T. .T. 4 4",
    "classes_table_readstructcdx": "4 .T. 2 .T. 4 4",
    "classes_table_indexontag": ".T. 1 .T. 2",
    "classes_table_write": ".T. 3 MODIFICADO 4 4 .T. .F. .F. .T. MODIFICADO 999 NUEVO 99.00 4 .F. .F.",
}


def normalize(data):
    return " ".join(line.strip() for line in data.decode("ascii").splitlines() if line.strip())


def records(data):
    count = int.from_bytes(data[4:8], "little")
    header, width = struct.unpack_from("<HH", data, 8)
    assert width == 37 and header >= 33 and len(data) >= header + count * width
    return [data[header + i * width:header + (i + 1) * width] for i in range(count)]


def check_written_table(before, after):
    old, new = records(before), records(after)
    assert len(old) == 3 and len(new) == 4, "expected one additional record"
    assert new[0] == old[0][:7] + b"MODIFICADO".ljust(20) + old[0][27:], "first record update"
    assert new[1:3] == old[1:3], "unrelated records changed"
    assert new[3] == b" " + b"999".ljust(6) + b"NUEVO".ljust(20) + b"99.00".ljust(10), "final record/recall"


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--compiler", required=True, type=Path)
    ap.add_argument("--harbour", required=True, type=Path)
    ap.add_argument("--mingw-bin", required=True, type=Path)
    ap.add_argument("--modes", default="native,static,dll")
    ap.add_argument("--output", type=Path)
    a = ap.parse_args()
    modes = a.modes.split(",")
    if not modes or any(m not in ("native", "static", "dll") for m in modes):
        ap.error("modes must be native, static, dll, or a comma-separated combination")
    if "native" in modes:
        modes = ["native"] + [m for m in modes if m != "native"]
    compiler, harbour, mingw = (p.resolve() for p in (a.compiler, a.harbour, a.mingw_bin))
    out = a.output.resolve() if a.output else Path(tempfile.mkdtemp(prefix="hrdbf-classes-"))
    if a.output:
        out.mkdir(parents=True, exist_ok=False)
    env = os.environ.copy()
    env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
    env["HBC_GCC"] = str(mingw / "gcc.exe")
    before = {n: (FIX / n).read_bytes() for n in SAMPLES}
    fixture = out / "index-fixture"
    fixture_build = subprocess.run(
        [sys.executable, str(ROOT / "tests/dbf/index-write/check_index_write.py"),
         "--compiler", str(compiler), "--harbour", str(harbour), "--mingw-bin", str(mingw),
         "--output", str(fixture), "--fixture-only"], env=env, capture_output=True, timeout=180)
    (out / "fixture.stdout").write_bytes(fixture_build.stdout)
    (out / "fixture.stderr").write_bytes(fixture_build.stderr)
    if fixture_build.returncode:
        print(f"FAIL Harbour index fixture: {fixture_build.stderr!r}; evidence in {out}")
        return 1
    index_before = {n: (fixture / n).read_bytes() for n in INDEX_SAMPLES}
    errors = 0
    created_cdx = {}
    structural_cdx = {}
    native_only = {"classes_table_indexontag"}
    total = 0
    for mode in modes:
        for name, expected in CASES.items():
            if mode != "native" and name in native_only:
                continue
            total += 1
            case = out / mode / name
            tabledir = case / "tests" / "gui-native"
            tabledir.mkdir(parents=True)
            for n in SAMPLES:
                shutil.copyfile(FIX / n, tabledir / n)
            if name == "classes_table_index":
                for n, data in index_before.items():
                    (case / n).write_bytes(data)
            if name == "classes_table_structcdx":
                (case / "prod.dbf").write_bytes(before[SAMPLES[0]])
            if name == "classes_table_indexontag":
                (case / "tagged.dbf").write_bytes(before[SAMPLES[0]])
            exe = case / (name + ".exe")
            command = [str(compiler), str(HERE / (name + ".prg")), str(exe),
                       "--target=windows", "-DHR_DBF_ONLY", "-I" + str(ROOT / "gui"),
                       "--with=" + str(ROOT / "gui" / "adoconnection.prg"),
                       "--with=" + str(ROOT / "gui" / "dbftable.prg")]
            if mode != "native":
                command += ["--harbour-rdd", "--harbour-dir=" + str(harbour)]
            if mode == "dll":
                command.append("--harbour-dll")
            try:
                if name == "classes_table_readcreatedcdx":
                    source_mode = "native" if "native" in modes else mode
                    assert source_mode in created_cdx, f"CDX creation case failed in {source_mode}"
                    (case / "created.cdx").write_bytes(created_cdx[source_mode])
                if name == "classes_table_readstructcdx":
                    source_mode = "native" if "native" in modes else mode
                    assert source_mode in structural_cdx, f"production CDX creation failed in {source_mode}"
                    dbf, cdx = structural_cdx[source_mode]
                    (case / "prod.dbf").write_bytes(dbf)
                    (case / "prod.cdx").write_bytes(cdx)
                c = subprocess.run(command, cwd=case, capture_output=True, env=env, timeout=180)
                (case / "build.stdout").write_bytes(c.stdout)
                (case / "build.stderr").write_bytes(c.stderr)
                (case / "build.rc").write_text(str(c.returncode))
                error = c.stderr.decode(errors="replace").strip()
                assert c.returncode == 0, "compile: " + error
                p = subprocess.run([str(exe)], cwd=case, capture_output=True, env=env, timeout=60)
                (case / "run.stdout").write_bytes(p.stdout)
                (case / "run.stderr").write_bytes(p.stderr)
                (case / "run.rc").write_text(str(p.returncode))
                assert p.returncode == 0 and not p.stderr, f"runtime rc={p.returncode}: {p.stderr!r}"
                observed = normalize(p.stdout)
                assert observed == expected, f"expected {expected!r}; received {observed!r}"
                assert (tabledir / SAMPLES[1]).read_bytes() == before[SAMPLES[1]], "unrelated DBF changed"
                if name == "classes_table_index":
                    for n, data in index_before.items():
                        assert (case / n).read_bytes() == data, f"read-only indexed file changed: {n}"
                    assert (tabledir / SAMPLES[0]).read_bytes() == before[SAMPLES[0]], "unrelated DBF changed"
                elif name == "classes_table_createindex":
                    assert not (case / "blocked.ntx").exists(), "read-only CreateIndex created a file"
                    ntx = (case / "created.ntx").read_bytes()
                    assert len(ntx) >= 2048 and len(ntx) % 1024 == 0, "invalid NTX file length"
                    assert ntx[22:28].upper() == b"PRECIO", "wrong NTX key expression"
                    assert records((tabledir / SAMPLES[0]).read_bytes()) == records(before[SAMPLES[0]]), "index creation modified DBF records"
                elif name == "classes_table_createcdx":
                    assert not (case / "blocked.ntx").exists(), "read-only CreateIndex created a file"
                    cdx = (case / "created.cdx").read_bytes()
                    assert len(cdx) >= 2048 and len(cdx) % 512 == 0, "invalid CDX file length"
                    dbf = (tabledir / SAMPLES[0]).read_bytes()
                    assert records(dbf) == records(before[SAMPLES[0]]), "index creation modified DBF records"
                    assert dbf[28] == before[SAMPLES[0]][28], "independent CDX changed DBF structural flags"
                    created_cdx[mode] = cdx
                elif name == "classes_table_readcreatedcdx":
                    assert (case / "created.cdx").read_bytes() == created_cdx[source_mode], "read-only CDX changed"
                    assert (tabledir / SAMPLES[0]).read_bytes() == before[SAMPLES[0]], "read-only DBF changed"
                elif name == "classes_table_structcdx":
                    dbf = (case / "prod.dbf").read_bytes()
                    cdx = (case / "prod.cdx").read_bytes()
                    assert dbf[28] & 1, "DBF production flag lost"
                    old, new = records(before[SAMPLES[0]]), records(dbf)
                    assert len(new) == 4 and new[:3] == old, "existing DBF records changed"
                    assert new[3] == b" " + b"004".ljust(6) + b"Nuevo".ljust(20) + b"05.00".ljust(10), "appended indexed record differs"
                    assert len(cdx) >= 3072 and len(cdx) % 512 == 0, "invalid production CDX"
                    structural_cdx[mode] = (dbf, cdx)
                elif name == "classes_table_readstructcdx":
                    dbf, cdx = structural_cdx[source_mode]
                    assert (case / "prod.dbf").read_bytes() == dbf, "read-only production DBF changed"
                    assert (case / "prod.cdx").read_bytes() == cdx, "read-only production CDX changed"
                elif name == "classes_table_indexontag":
                    dbf = (case / "tagged.dbf").read_bytes()
                    cdx = (case / "tagged.cdx").read_bytes()
                    expected_dbf = bytearray(before[SAMPLES[0]])
                    expected_dbf[28] |= 1
                    assert dbf == expected_dbf, "tag creation must only mark byte 28"
                    assert len(cdx) >= 3072 and len(cdx) % 512 == 0, "invalid native tag"
                elif name == "classes_table":
                    assert (tabledir / SAMPLES[0]).read_bytes() == before[SAMPLES[0]], "read-only DBF changed"
                else:
                    check_written_table(before[SAMPLES[0]], (tabledir / SAMPLES[0]).read_bytes())
                print("PASS", name, mode, observed, flush=True)
            except (AssertionError, OSError, subprocess.TimeoutExpired, UnicodeError) as e:
                errors += 1
                print("FAIL", name, mode, str(e), flush=True)
    print(f"{total-errors}/{total} class cases passed; evidence in {out}")
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
