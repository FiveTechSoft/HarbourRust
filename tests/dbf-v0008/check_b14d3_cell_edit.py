"""B14D3 native Windows GUI gate. Never uses the user's DBFs."""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile
from check_b14a_browse_grid import normalized

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
OPEN .T. .T.
FIELDS .T. .T.
BIND .T. .T. .T. .T.
ORDER 3 A 2 2 1
EDIT_C 1 EDIT EDIT EDIT .T.
EDIT_L 1 .F. No .T.
BAD -1 -1 -1 -1 EDIT
CANCEL .T. 0 -1 EDIT
DIRTY -1 DIRT EDIT
DISCARD .T.
STALE_BEGIN .T.
STALE_COMMIT -1 EXT .T.
REFRESH .T. .T.
EDIT_AGAIN 1 NEW
NAV_BEGIN .T. .T. -1 2
UNBOUND -1 .T.
"""

from check_b14d1_datasource_post import make_table

def fixtures():
    return {"work.dbf": make_table([("C","OLD",True,30),("A","TWO",False,10),("B","NEW",True,20)]),
            "other.dbf": make_table([("X","ONE",True,1),("Y","TWO",False,2)]),
            "empty.dbf": make_table([])}

def verify(directory, original):
    for filename in ("other.dbf","empty.dbf"):
        assert (directory/filename).read_bytes() == original[filename], filename
    raw = (directory/"work.dbf").read_bytes()
    count, header, width = struct.unpack_from("<IHH", raw, 4)
    assert (count,header,width) == (3,161,13)
    assert raw[32:header] == original["work.dbf"][32:header]
    assert [raw[header+i*width:header+(i+1)*width] for i in range(count)] == [
        b" C NEW F   30", b" A TWO F   10", b" B NEW T   20"]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    parser.add_argument("--mingw-bin", type=Path)
    parser.add_argument("--compile-only", action="store_true",
                        help="Generate and verify a Windows PE64 on another host, do not execute.")
    parser.add_argument("--manual", action="store_true", help="Open the sample form with modal editing buttons.")
    args = parser.parse_args()
    if os.name != "nt" and not args.compile_only:
        parser.error("native GUI execution requires Windows")
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw / "gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14d3-views-") as tmp:
        directory = Path(tmp)
        original = fixtures()
        for name, raw in original.items():
            (directory/name).write_bytes(raw)
        exe = directory/"sync.exe"
        cmd = [str(args.compiler.resolve()), str(HERE/"b14d3_cell_edit.prg"),
               str(exe), "--target=windows", "-DHR_DBF_ONLY",
               "-DHR_DBF_BROWSE", "-DHR_DBF_DATASOURCE_GUI", "-DHR_DBF_DATASOURCE_VIEWS", "-DHR_DBF_DATASOURCE_CELL_EDIT",
               "-DHR_DBF_DATASOURCE_CONTROLS", "-DHR_DBF_DATASOURCE_EDIT",
               "-DHR_DBF_DATASOURCE_POST", "-DHR_DBF_DATASOURCE_SYNC", "-I"+str(ROOT/"gui")]
        for module in ("adoconnection", "dbftable", "datasource", "classes", "dbcontrols", "dbbrowse"):
            cmd.append("--with="+str(ROOT/"gui"/(module+".prg")))
        if args.manual:
            cmd.append("-DHR_DBF_CELL_MANUAL")
        build = subprocess.run(cmd, cwd=directory, env=env, capture_output=True, text=True, timeout=180)
        assert build.returncode == 0 and exe.is_file(), (build.stdout, build.stderr)
        pe = exe.read_bytes()
        offset, = struct.unpack_from("<I", pe, 0x3c)
        assert pe[:2] == b"MZ" and pe[offset:offset+6] == b"PE\0\0\x64\x86"
        if args.compile_only:
            print("PASS B14D3 cross-compilation PE64 (execution pending)")
            return
        if args.manual:
            print("Manual: choose a row, then click Editar categoria Browse / Editar activo Grid. Close the form to finish.", flush=True)
            subprocess.run([str(exe)], cwd=directory, env=env, check=True)
            print("Manual session ended (no automated GUI result asserted).")
            return
        ran = subprocess.run([str(exe)], cwd=directory, env=env, capture_output=True, text=True, timeout=60)
        assert ran.returncode == 0 and not ran.stderr, (ran.returncode, ran.stdout, ran.stderr)
        assert normalized(ran.stdout) == normalized(EXPECTED), (ran.stdout, EXPECTED)
        verify(directory, original)
        print("PASS B14D3 native GUI (C/L cell edits, map, dirty/stale guard, cancel, invalid inputs, area, persisted bytes)")

if __name__ == "__main__":
    main()
