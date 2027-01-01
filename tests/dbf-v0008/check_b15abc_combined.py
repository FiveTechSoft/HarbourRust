"""B15 integration: native Windows virtual DBF query, cell editing and CRUD."""
import argparse, os, struct, subprocess, tempfile
from pathlib import Path
from check_b14d1_datasource_post import make_table
from check_b14a_browse_grid import normalized
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXPECTED = """
OPEN .T. .T.
BIND .T. .T.
ORDER .T. A
SEARCH .T. 3 1 1
FILTER .T. 1 1
EDIT 1 EDIT 3
CLEAR .T. 3
SEEK_B .T. 3
DELETE .T.
SEEK_DELETED .T. .T.
RECALL .T. .F.
NATURAL .T.
APPEND .T. 4 4
NEW_ROW 3 4
NEW_KEY 1
NEW_CAT 1
SYNC D ADD 3 3 .T.
"""
FLAGS = ["HR_DBF_BROWSE", "HR_DATASOURCE_UNIVERSAL"] + [
    "HR_DBF_DATASOURCE_" + n for n in (
        "GUI","VIEWS","CONTROLS","EDIT","POST","SYNC","PAGING",
        "CELL_EDIT","VIRTUAL","DBLCLICK","EXTENDED_CELLS",
        "VIRTUAL_EDIT","VIRTUAL_CRUD","VIRTUAL_QUERY")
]
def verify(d, orig):
    assert (d/"other.dbf").read_bytes() == orig["other.dbf"]
    raw=(d/"work.dbf").read_bytes()
    count, header, width=struct.unpack_from("<IHH",raw,4)
    assert (count,header,width)==(4,161,13), (count,header,width)
    assert raw[32:header]==orig["work.dbf"][32:header]
    expected=make_table([("C","OLD",True,30),("A","TWO",False,10),("B","EDIT",True,20)])
    assert raw[header:header+3*width]==expected[header:header+3*width]
    assert raw[header+3*width:header+3*width+7]==b" D ADD ",raw[header+3*width:]
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=Path)
    p.add_argument("--mingw-bin",type=Path)
    p.add_argument("--compile-only",action="store_true")
    a=p.parse_args()
    if os.name!="nt" and not a.compile_only: p.error("native GUI requires Windows")
    env=os.environ.copy()
    if a.mingw_bin:
        m=a.mingw_bin.resolve()
        env["PATH"]=str(m)+os.pathsep+env.get("PATH","")
        env["HBC_GCC"]=str(m/"gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b15-combined-") as tmp:
        d=Path(tmp); exe=d/"combined.exe"
        orig={"work.dbf":make_table([("C","OLD",True,30),("A","TWO",False,10),("B","NEW",True,20)]),
              "other.dbf":make_table([("X","KEEP",True,88)])}
        for n,v in orig.items(): (d/n).write_bytes(v)
        cmd=[str(a.compiler.resolve()),str(HERE/"b15abc_combined.prg"),str(exe),"--target=windows","-I"+str(ROOT/"gui")]
        cmd += ["-D"+f for f in FLAGS]
        cmd += ["--with="+str(ROOT/"gui"/(m+".prg")) for m in (
            "adoconnection","dbftable","datasource","classes","dbcontrols","dbbrowse","datasource_snapshot")]
        b=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=240)
        assert b.returncode==0 and exe.is_file(), (b.stdout,b.stderr)
        pe=exe.read_bytes(); off,=struct.unpack_from("<I",pe,60)
        assert pe[:2]==b"MZ" and pe[off:off+6]==b"PE\0\0\x64\x86"
        if a.compile_only:
            print("PASS B15ABC combined PE64 compilation (Windows execution pending)")
            return
        r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=120)
        assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
        assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
        verify(d,orig)
        print("PASS B15ABC native GUI (indexed search, filter, virtual cell edit, delete/recall, append, persisted bytes and caller area)")
if __name__=="__main__":main()
