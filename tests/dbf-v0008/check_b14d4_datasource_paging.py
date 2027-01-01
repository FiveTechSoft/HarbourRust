"""B14D4 synthetic Windows paging gate; never touches production DBFs."""
import argparse, os, struct, subprocess, tempfile, time
from pathlib import Path
from check_b14a_browse_grid import normalized
from check_b08_b09_v0013 import fixture

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
COUNT = 12345
FIELDS = [('KEY', 'C', 6, 0)]
def fixtures():
    # Keys descending in physical order, with two invisible records under
    # SET DELETED ON in the later scope test.
    raw = bytearray(fixture(FIELDS, [(f'{k:06d}'.encode(),)
                                  for k in range(COUNT, 0, -1)]))
    header, width = struct.unpack_from("<HH", raw, 8)
    for key in (10128, 10256):
        raw[header+(COUNT-key)*width] = ord("*")
    return {"work.dbf": bytes(raw), "other.dbf": fixture(FIELDS, [(b"OTHER ",)]),
            "empty.dbf": fixture(FIELDS, [])}
EXPECTED = """
OPEN .T. .T. .T.
BIND .T. .T. .T.
NATURAL 12345 97 1 128 128 012345 012218 .T.
TAIL .T. 97 12289 57 57 000057
LAST .T. 12345 56 56
EOF .T. .T. -1 -1
BACK .T. 12345 56 .T.
LIMITS .F. .F. .F. .F. 128
GOTO .T. 80 127 127
CROSS .T. 10241 81 0 0
PAGES .T. 10113 80 .T. 10241 81
ORDER .T. 12345 0 000001 000128
ORDERPAGE .T. 2105 81 010241 010368
SCOPE .T. 259 3 1 010100 010228
SCOPETAIL .T. 1988 3 3 010358
SELECT .T. 1986 2 2 .T.
FORM .T. .T.
DIRTY .F. 1986 3 EDITED
CLEAN .T. .T. 2246 1
UNFORM .T.
EMPTY .T. 0 0 0 0 .F.
UNBIND .T. .T. 0 .T.
"""
FLAGS = ["-DHR_DBF_ONLY", "-DHR_DBF_BROWSE", "-DHR_DBF_DATASOURCE_GUI",
         "-DHR_DBF_DATASOURCE_VIEWS", "-DHR_DBF_DATASOURCE_CONTROLS",
         "-DHR_DBF_DATASOURCE_EDIT", "-DHR_DBF_DATASOURCE_POST",
         "-DHR_DBF_DATASOURCE_SYNC", "-DHR_DBF_DATASOURCE_PAGING"]
def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    p.add_argument("--mingw-bin", type=Path)
    p.add_argument("--compile-only", action="store_true")
    args = p.parse_args()
    if os.name != "nt" and not args.compile_only:
        p.error("native GUI execution requires Windows")
    env = os.environ.copy()
    if args.mingw_bin:
        mingw = args.mingw_bin.resolve()
        env["PATH"] = str(mingw) + os.pathsep + env.get("PATH", "")
        env["HBC_GCC"] = str(mingw/"gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14d4-") as tmp:
        d = Path(tmp)
        original = fixtures()
        for name, data in original.items():
            (d/name).write_bytes(data)
        exe = d/"paging.exe"
        cmd = [str(args.compiler.resolve()), str(HERE/"b14d4_datasource_paging.prg"),
               str(exe), "--target=windows", *FLAGS, "-I"+str(ROOT/"gui")]
        for module in ("adoconnection","dbftable","datasource","classes","dbcontrols","dbbrowse"):
            cmd.append("--with="+str(ROOT/"gui"/(module+".prg")))
        built = subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
        assert built.returncode==0 and exe.is_file(), (built.stdout,built.stderr)
        pe=exe.read_bytes()
        offset,=struct.unpack_from("<I",pe,0x3c)
        assert pe[:2]==b"MZ" and pe[offset:offset+6]==b"PE\0\0\x64\x86"
        if args.compile_only:
            print("PASS B14D4 cross-compilation PE64 (Windows GUI execution pending)")
            return
        start=time.perf_counter()
        ran=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=120)
        elapsed=time.perf_counter()-start
        assert ran.returncode==0 and not ran.stderr,(ran.returncode,ran.stdout,ran.stderr)
        assert normalized(ran.stdout)==normalized(EXPECTED),(ran.stdout,EXPECTED)
        for name,data in original.items():
            assert (d/name).read_bytes()==data,name
        print(f"PASS B14D4 native GUI ({COUNT} records, max 128 rows/view, {elapsed:.3f} s total including index creation)")
if __name__=="__main__":
    main()
