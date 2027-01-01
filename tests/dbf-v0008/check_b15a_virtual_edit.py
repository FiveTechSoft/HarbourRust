"""B15A native Windows virtual direct-cell edits + actual mouse modal gate."""
import argparse, os, struct, subprocess, tempfile
from pathlib import Path
from check_b14a_browse_grid import normalized
from check_b14d1_datasource_post import make_table
import check_b14d6_datasource_dblclick as modal

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
EXPECTED="""OPEN .T. .T.
BIND .T. .T. 3 3
GUARD -1 -1 -1
WRITE 1 EDIT 2 .T.
BEGIN .T.
STALE -1 ALT
REFRESH .T.
CANCEL .T. 0 -1
REORDER 1 2 2 2 D
NUM 1 42
MOVE .T. 3 0
LOGIC 1 .F. .T.
BOUNDARY .T. .T. -1
UNBOUND -1"""
INITIAL=[("C","OLD",True,30),("A","TWO",False,10),("B","NEW",True,20)]
DIRECT_EXPECTED=[("C","OLD",True,30),("D","ALT",False,42),("B","NEW",False,20)]
MODAL_EXPECTED=[("C","OLD",True,30),("A","EDIT",False,10),("B","NEW",False,20)]
FLAGS=modal.FLAGS+["HR_DBF_DATASOURCE_VIRTUAL","HR_DBF_DATASOURCE_VIRTUAL_EDIT","HR_DBF_DATASOURCE_EXTENDED_CELLS"]

def verify(d,original,rows):
    actual=(d/"work.dbf").read_bytes()
    count,h,w=struct.unpack_from("<IHH",actual,4)
    assert (count,h,w)==(3,161,13)
    assert actual[32:h]==original[32:h]
    assert actual[h:h+count*w]==make_table(rows)[h:h+count*w],actual[h:]
    assert (d/"other.dbf").read_bytes()==make_table([("X","ONE",True,1)])

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=Path)
    p.add_argument("--mingw-bin",type=Path)
    p.add_argument("--compile-only",action="store_true")
    p.add_argument("--all-features",action="store_true",help="Include D5 snapshot profile")
    a=p.parse_args()
    if os.name!="nt" and not a.compile_only: p.error("native GUI requires Windows")
    env=os.environ.copy()
    if a.mingw_bin:
        m=a.mingw_bin.resolve()
        env["PATH"]=str(m)+os.pathsep+env.get("PATH","")
        env["HBC_GCC"]=str(m/"gcc.exe")
    flags=FLAGS.copy()
    modules=["adoconnection","dbftable","datasource","classes","dbcontrols","dbbrowse"]
    if a.all_features:
        flags.remove("HR_DBF_ONLY")
        flags.append("HR_DATASOURCE_UNIVERSAL")
        modules.append("datasource_snapshot")
    for src in ("b15a_virtual_edit","b15a_virtual_dblclick"):
        with tempfile.TemporaryDirectory(prefix="hr-b15a-") as tmp:
            d=Path(tmp);exe=d/"virtual.exe"
            original=make_table(INITIAL)
            (d/"work.dbf").write_bytes(original)
            (d/"other.dbf").write_bytes(make_table([("X","ONE",True,1)]))
            cmd=[str(a.compiler.resolve()),str(HERE/(src+".prg")),str(exe),"--target=windows","-I"+str(ROOT/"gui")]
            cmd += ["-D"+f for f in flags]
            cmd += ["--with="+str(ROOT/"gui"/(m+".prg")) for m in modules]
            b=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
            assert b.returncode==0,(b.stdout,b.stderr)
            pe=exe.read_bytes();off=struct.unpack_from("<I",pe,60)[0]
            assert pe[:2]==b"MZ" and pe[off:off+6]==b"PE\0\0\x64\x86"
            if a.compile_only:
                print("PASS B15A",src,"PE64 compile-only (execution pending)")
                continue
            if src=="b15a_virtual_edit":
                r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=120)
                assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
                assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
                verify(d,original,DIRECT_EXPECTED)
                print("PASS B15A virtual direct cell edits (wrong row/column, indexed reorder, stale, cancel, numeric/logical, bytes)")
            else:
                modal.TITLE="B15A HarbourRust gate"
                proc=subprocess.Popen([str(exe)],cwd=d,env=env,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
                driver=None
                try:
                    driver=modal.Driver(proc)
                    driver.run()
                    out,err=proc.communicate(timeout=15)
                    assert proc.returncode==0 and not err,(proc.returncode,out,err)
                    assert normalized(out)==normalized(modal.EXPECTED),(out,modal.EXPECTED)
                    verify(d,original,MODAL_EXPECTED)
                    print("PASS B15A native virtual modal double-click (both views, cancel, real persisted bytes)")
                finally:
                    if driver: driver.close()
                    if proc.poll() is None:
                        proc.kill()
                        out,err=proc.communicate()
                        print(out,err)
if __name__=="__main__": main()
