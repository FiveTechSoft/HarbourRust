"""B14D1 native Windows GUI gate. Never uses the user's DBFs."""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile
from check_b08_b09_v0013 import fixture
from check_b14a_browse_grid import normalized

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FIELDS = [('KEY', 'C', 2, 0), ('CAT', 'C', 4, 0),
          ('ACTIVE', 'L', 1, 0), ('NUM', 'N', 5, 0)]
EXPECTED = """
OPEN .T. .T. .T. .T.
BIND .T. .T. .T. .T.
NO_REFRESH -1 .T.
REFRESH 4
SAVE 3 AA NEW .F. 10 .T.
SINGLE_USE -1
WIDTH -1 AA NEW .T.
DUPLICATE -1 AA
BAD_BIND -1 AA
STALE_REC -1 2 B .T.
STALE_VALUE -1 DIFF
WRONG_SOURCE -1 A .T.
SHARED -1 .T.
SHARED_REFRESH -1
READONLY -1 .T.
UNBOUND -1
EMPTY_FORM_REFRESH 0
EMPTY_FORM_SAVE 0
EOF -1 .T. .T.
DESTROYED -1 .T.
"""

def make_table(rows):
    return fixture(FIELDS, [(key.encode().ljust(2), cat.encode().ljust(4),
                            b'T' if flag else b'F', f'{num:5d}'.encode())
                           for key, cat, flag, num in rows])

def fixtures():
    return {"work.dbf": make_table([("A", "OLD", True, 10), ("B", "TWO", False, 20)]),
            "other.dbf": make_table([("X", "ONE", True, 1), ("Y", "TWO", False, 2)]),
            "shared.dbf": make_table([("S", "SHR", True, 3)]),
            "alt.dbf": make_table([("A", "OLD", True, 10), ("B", "TWO", False, 20)])}

def verify(directory, original):
    for filename in ("other.dbf", "shared.dbf", "alt.dbf"):
        assert (directory / filename).read_bytes() == original[filename], filename
    raw = (directory / "work.dbf").read_bytes()
    count, header, width = struct.unpack_from("<IHH", raw, 4)
    assert (count, header, width) == (2, 161, 13), (count, header, width)
    expected = [b" AANEW F   10", b" B TWO F   20"]
    rows = [raw[header+i*width:header+(i+1)*width] for i in range(count)]
    assert rows == expected, rows
    assert raw[32:header] == original["work.dbf"][32:header]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    parser.add_argument("--mingw-bin", type=Path)
    parser.add_argument("--compile-only", action="store_true",
                        help="Generate and verify a Windows PE64 on another host, do not execute.")
    args = parser.parse_args()
    if os.name != "nt" and not args.compile_only:
        parser.error("native GUI execution requires Windows")
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14d1-post-") as tmp:
        directory = Path(tmp)
        original = fixtures()
        for name, raw in original.items():
            (directory/name).write_bytes(raw)
        exe = directory/"post.exe"
        cmd = [str(args.compiler.resolve()), str(HERE/"b14d1_datasource_post.prg"),
               str(exe), "--target=windows", "-DHR_DBF_ONLY",
               "-DHR_DBF_DATASOURCE_CONTROLS", "-DHR_DBF_DATASOURCE_EDIT",
               "-DHR_DBF_DATASOURCE_POST", "-I"+str(ROOT/"gui")]
        for module in ("adoconnection", "dbftable", "datasource", "classes", "dbcontrols"):
            cmd.append("--with="+str(ROOT/"gui"/(module+".prg")))
        build = subprocess.run(cmd, cwd=directory, env=env, capture_output=True, text=True, timeout=180)
        assert build.returncode == 0 and exe.is_file(), (build.stdout, build.stderr)
        pe = exe.read_bytes()
        offset, = struct.unpack_from("<I", pe, 0x3c)
        assert pe[:2] == b"MZ" and pe[offset:offset+6] == b"PE\0\0\x64\x86"
        if args.compile_only:
            print("PASS B14D1 cross-compilation PE64 (execution pending)")
            return
        ran = subprocess.run([str(exe)], cwd=directory, env=env, capture_output=True, text=True, timeout=60)
        assert ran.returncode == 0 and not ran.stderr, (ran.returncode, ran.stdout, ran.stderr)
        assert normalized(ran.stdout) == normalized(EXPECTED), (ran.stdout, EXPECTED)
        verify(directory, original)
        print("PASS B14D1 native GUI (post C/L, preflight, stale records, source restrictions, area, persisted bytes)")

if __name__ == "__main__":
    main()
