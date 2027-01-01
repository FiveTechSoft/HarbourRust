"""B14D7 genuine DBF/DBT and GUI native Windows; no production data."""
import argparse, os, struct, subprocess, tempfile
from pathlib import Path
from check_b08_b09_v0013 import fixture
from check_b14a_browse_grid import normalized
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FIELDS = [("NUM", "N", 8, 2), ("FLOAT", "F", 8, 2), ("WHEN", "D", 8, 0), ("NOTE", "M", 10, 0)]
def fixtures():
    data = bytearray(fixture(FIELDS, [(b"    1.23", b"    2.34", b"20240102", b"         1")]))
    data[0] = 0x83
    memo = bytearray(1024)
    struct.pack_into("<I", memo, 0, 2)
    memo[512:517] = b"OLD\x1a\x1a"
    return {"work.dbf": bytes(data), "work.dbt": bytes(memo),
            "other.dbf": fixture([("KEY","C",1,0)],[(b"X",)])}
def verify(d, original):
    assert (d/"other.dbf").read_bytes() == original["other.dbf"]
    raw=(d/"work.dbf").read_bytes()
    count,h,w=struct.unpack_from("<IHH",raw,4)
    assert count==1 and w==35 and raw[32:h]==original["work.dbf"][32:h]
    row=raw[h:h+w]
    assert row[:25]==b"   -12.34   45.6720000102", row
    block=int(row[25:35]); memo=(d/"work.dbt").read_bytes()
    assert memo[block*512:block*512+12] == b"FINAL MEMO\x1a\x1a", (block,memo[block*512:block*512+12])
EXPECTED = """OPEN .T. .T.
BIND .T. .T. .T.
BAD -1 -1 -1 -1 -1
NUMBER 1 -12.34 .T.
FLOAT 1 45.67
DATE 1 20240229 .T.
MEMO 1 NEW MEMO
BEGIN .T.
STALE_CENTURY -1 19240229
REFRESH .T.
EMPTY_DATE 1 .T.
EMPTY_MEMO 1 0
FINAL 1 1 .T."""
FLAGS = ["HR_DBF_ONLY","HR_DBF_BROWSE","HR_DBF_DATASOURCE_GUI","HR_DBF_DATASOURCE_VIEWS","HR_DBF_DATASOURCE_CELL_EDIT","HR_DBF_DATASOURCE_EXTENDED_CELLS","HR_DBF_DATASOURCE_CONTROLS","HR_DBF_DATASOURCE_EDIT","HR_DBF_DATASOURCE_POST","HR_DBF_DATASOURCE_SYNC"]
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",type=Path,required=True)
    p.add_argument("--mingw-bin",type=Path)
    p.add_argument("--compile-only",action="store_true")
    a=p.parse_args()
    if os.name!="nt" and not a.compile_only:
        p.error("native GUI requires Windows")
    env=os.environ.copy()
    if a.mingw_bin:
        b=a.mingw_bin.resolve()
        env["PATH"]=str(b)+os.pathsep+env.get("PATH","")
        env["HBC_GCC"]=str(b/"gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14d7-") as tmp:
        d=Path(tmp); original=fixtures()
        for k,v in original.items(): (d/k).write_bytes(v)
        exe=d/"edit.exe"
        cmd=[str(a.compiler.resolve()),str(HERE/"b14d7_extended_cells.prg"),str(exe),"--target=windows","-I"+str(ROOT/"gui")]+["-D"+f for f in FLAGS]
        cmd+=["--with="+str(ROOT/"gui"/(m+".prg")) for m in ("adoconnection","dbftable","datasource","classes","dbcontrols","dbbrowse")]
        b=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
        assert b.returncode==0,(b.stdout,b.stderr)
        pe=exe.read_bytes(); off,=struct.unpack_from("<I",pe,60)
        assert pe[:2]==b"MZ" and pe[off:off+6]==b"PE\0\0\x64\x86"
        if a.compile_only:
            print("PASS B14D7 PE64 compile (execution pending)")
            return
        r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
        assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
        assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
        verify(d,original)
        print("PASS B14D7 native GUI (N/F/D/M edits, bounds, invalid dates, stale century, DBT bytes)")
if __name__=="__main__": main()
