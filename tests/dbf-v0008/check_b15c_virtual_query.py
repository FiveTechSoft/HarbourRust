"""B15C production DBF query methods, console Linux/Windows plus Windows virtual GUI."""
import argparse, os, struct, subprocess, tempfile, time
from pathlib import Path
from check_b08_b09_v0013 import fixture
from check_b14a_browse_grid import normalized

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
EXPECTED="""
CLOSED .F. .F. .F.
OPEN .T. .T.
GUI_BIND .T. .T. 5 5 0 0
NO_ORDER .F. 1 .F. 1
ORDER .T. 2 A .T.
SEEK .T. 3 3
GUI_SEEK 2 2 B
MISS .F. .T. 0
GUI_MISS -1 -1
FIL_C .T. 1 3 .T. .T.
GUI_FIL 1 1 0 0 B
FIL_MISS .F. .T.
FIL_HIT .T. 3
INVALID .F. .F. .F. .F.
INVALID2 .F. .F. .F. 1 3
CLEAR .T. 0 5 2
FIL_N .T. 3 3
GUI_NUM 3 3 B C
FIL_NUMERIC .T. 2 4
FIL_L .T. 1 2
FIL_NE .T. 3 3
EMPTY .T. 0 .T. .T.
GUI_EMPTY 0 0 -1 -1
NATURAL .T. .T. 1 C 5
GUI_NATURAL 5 5 0 0 C
OTHER .T. 1 X 0
GUI_UNBIND 0 0
EDGE_OPEN .T.
EDGE_MAX .T. 1 2
EDGE_REJECT .F. .F. 1 2
EDGE_N .T. 2 .F. 2
EDGE_CLEAR .T. 2
"""
FIELDS=[('KEY','C',2,0),('NUM','N',8,2),('ACTIVE','L',1,0)]
def make(rows):
    return fixture(FIELDS,[(key.encode().ljust(2),f'{n:8.2f}'.encode(),b'T' if active else b'F') for key,n,active in rows])

def run(a, d, gui, env):
    orig={"work.dbf":make([("C",30.25,True),("A",10.50,False),("B",20,True),("BC",21.75,True),("A",11.25,True)]),
          "other.dbf":make([("X",100,True)]),
          "edge.dbf":fixture([("MAXC","C",60,0),("TOOWIDE","C",61,0),("AMOUNT","N",16,2),("2BAD","C",2,0)],
               [(b"A".ljust(60),b"A".ljust(61),b"1.50".rjust(16),b"A "),
                (b"B".ljust(60),b"B".ljust(61),b"2.50".rjust(16),b"B ")])}
    for name,data in orig.items(): (d/name).write_bytes(data)
    target="windows" if gui or os.name=="nt" else "linux"
    exe=d/("query.exe" if target=="windows" else "query")
    flags=["HR_DBF_ONLY","HR_DBF_DATASOURCE_VIRTUAL_QUERY"]
    mods=["adoconnection","dbftable","datasource"]
    if gui:
        flags+=["HR_B15C_GUI_TEST","HR_DBF_BROWSE"]+["HR_DBF_DATASOURCE_"+f for f in ("GUI","VIEWS","CONTROLS","EDIT","POST","SYNC","PAGING","CELL_EDIT","VIRTUAL")]
        mods+=["classes","dbcontrols","dbbrowse"]
    cmd=[str(a.compiler.resolve()),str(HERE/"b15c_virtual_query.prg"),str(exe),"--target="+target,"-I"+str(ROOT/"gui")]
    if target=="linux": cmd+=["--external-as"]
    cmd+=["-D"+f for f in flags]+["--with="+str(ROOT/"gui"/(m+".prg")) for m in mods]
    b=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
    assert b.returncode==0,(b.stdout,b.stderr)
    if target=="windows":
        pe=exe.read_bytes();off,=struct.unpack_from("<I",pe,60)
        assert pe[:2]==b"MZ" and pe[off:off+6]==b"PE\0\0\x64\x86"
    if a.compile_only:
        print("PASS B15C",target,"GUI" if gui else "console","compile-only (execution pending)")
        return
    start=time.perf_counter()
    r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
    assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
    expected=normalized(EXPECTED)
    if not gui: expected=[line for line in expected if not line.startswith("GUI_")]
    assert normalized(r.stdout)==expected,(r.stdout,expected)
    for name,data in orig.items(): assert (d/name).read_bytes()==data,(name,"query modified DBF")
    print(f"PASS B15C {target} {'native virtual GUI' if gui else 'console'} (order, indexed seek, C/N/L filters, rejects, area, unchanged bytes; {time.perf_counter()-start:.3f}s)")

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=Path)
    p.add_argument("--mingw-bin",type=Path)
    p.add_argument("--gui",action="store_true")
    p.add_argument("--compile-only",action="store_true")
    a=p.parse_args()
    if a.gui and os.name!="nt" and not a.compile_only: p.error("native GUI requires Windows")
    env=os.environ.copy()
    if a.mingw_bin:
        m=a.mingw_bin.resolve();env["PATH"]=str(m)+os.pathsep+env.get("PATH","");env["HBC_GCC"]=str(m/"gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b15c-") as tmp:
        run(a,Path(tmp),a.gui,env)
if __name__=="__main__":main()
