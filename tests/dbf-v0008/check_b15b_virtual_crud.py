"""B15B native Windows owner-data record CRUD, using real temporary DBF/NTX."""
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
FIELDS = [("KEY", "C", 2, 0), ("CAT", "C", 4, 0), ("ACTIVE", "L", 1, 0)]
EXPECTED = """
OPEN .T. .T.
BIND .T. .T. .T. .T. .T. .T.
INITIAL 2 0 0 3 A
WRONG .F. -1 .F.
MISMATCH .F. 2 .T.
APPEND .T. 4 4 4 4 0 0 .T.
DIRTY .F. .F. 4 NEW
SAVE 3 4 3 3 D NEW .T.
INVALID -1 D .T.
BEFORE_DELETE .T. .T. 1 1
DELETE .T. 4 3 3 C 1 .T.
RECALL_LIVE .F.
REAPPEAR .T. .T. .T. 1 1
RECALL .T. .F. 4
DELETE_FLAG .T. .T. .T.
ALREADY .T. .F.
STALE_COUNT .F. 4
EOF .T. .F. -1
READONLY .T. .F. -1 .F.
BACK .T. 4
UNBIND .T. .F. .T. .T. 2 .T.
"""


def fixtures():
    return {
        "work.dbf": fixture(FIELDS, [
            (b"C ", b"THR ", b"T"), (b"A ", b"OLD ", b"F"), (b"B ", b"TWO ", b"F"),
        ]),
        "other.dbf": fixture(FIELDS, [(b"X ", b"ONE ", b"T"), (b"Y ", b"TWO ", b"F")]),
    }


def verify(directory, original):
    raw = (directory / "work.dbf").read_bytes()
    assert (directory / "other.dbf").read_bytes() == original["other.dbf"]
    count, header, width = struct.unpack_from("<IHH", raw, 4)
    assert (count, width) == (4, 8), (count, width)
    assert raw[32:header] == original["work.dbf"][32:header]
    rows = [raw[header+i*width:header+(i+1)*width] for i in range(count)]
    assert rows == [b" C THR T", b"*A OLD F", b" B TWO F", b" D NEW T"], rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    parser.add_argument("--mingw-bin", type=Path)
    parser.add_argument("--compile-only", action="store_true")
    parser.add_argument("--all-features", action="store_true",
                        help="Compile with universal, virtual cell editing and extended cells active as well")
    args = parser.parse_args()
    if os.name != "nt" and not args.compile_only:
        parser.error("native GUI requires Windows")
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    flags = ["HR_DBF_ONLY", "HR_DBF_BROWSE"] + ["HR_DBF_DATASOURCE_" + s for s in (
        "GUI", "VIEWS", "CONTROLS", "EDIT", "POST", "SYNC", "PAGING", "CELL_EDIT", "VIRTUAL", "VIRTUAL_CRUD")]
    modules = ["adoconnection", "dbftable", "datasource", "classes", "dbcontrols", "dbbrowse"]
    if args.all_features:
        flags.remove("HR_DBF_ONLY")
        flags += ["HR_DATASOURCE_UNIVERSAL", "HR_DBF_DATASOURCE_DBLCLICK",
                  "HR_DBF_DATASOURCE_EXTENDED_CELLS", "HR_DBF_DATASOURCE_VIRTUAL_EDIT"]
        modules.append("datasource_snapshot")
    with tempfile.TemporaryDirectory(prefix="hr-b15b-crud-") as tmp:
        directory = Path(tmp)
        original = fixtures()
        for name, raw in original.items():
            (directory / name).write_bytes(raw)
        exe = directory / "crud.exe"
        cmd = [str(args.compiler.resolve()), str(HERE / "b15b_virtual_crud.prg"),
               str(exe), "--target=windows", "-I" + str(ROOT / "gui")]
        cmd += ["-D" + flag for flag in flags]
        cmd += ["--with=" + str(ROOT / "gui" / (m + ".prg")) for m in modules]
        build = subprocess.run(cmd, cwd=directory, env=env, capture_output=True, text=True, timeout=180)
        assert build.returncode == 0 and exe.is_file(), (build.stdout, build.stderr)
        pe = exe.read_bytes()
        offset, = struct.unpack_from("<I", pe, 60)
        assert pe[:2] == b"MZ" and pe[offset:offset+6] == b"PE\0\0\x64\x86"
        if args.compile_only:
            print("PASS B15B virtual CRUD PE64 compile-only (Windows execution pending)")
            return
        ran = subprocess.run([str(exe)], cwd=directory, env=env, capture_output=True, text=True, timeout=60)
        assert ran.returncode == 0 and not ran.stderr, (ran.returncode, ran.stdout, ran.stderr)
        assert normalized(ran.stdout) == normalized(EXPECTED), (ran.stdout, EXPECTED)
        verify(directory, original)
        print("PASS B15B native virtual CRUD (append, form save, indexed reordering, logical delete/recall, dirty/stale guards, bytes)")

if __name__ == "__main__":
    main()
