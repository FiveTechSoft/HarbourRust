"""B14D5 Windows GUI and disconnected COM ADO; includes all new defines."""
import argparse, os, struct, subprocess, tempfile
from pathlib import Path
from check_b14a_browse_grid import normalized

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
EXPECTED="""
ARRAY .T.
BIND .T. .T. 2 2
FIRST A A 0 0
NEXT .T. 2 1 1
REJECT .F. .F. .F. B
ADO .T. test_value 11 11 11
ADO_NEXT .T. 22 1 1
"""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", type=Path, required=True)
    p.add_argument("--mingw-bin", type=Path)
    p.add_argument("--compile-only", action="store_true")
    a=p.parse_args()
    if os.name!="nt" and not a.compile_only:
        p.error("Windows GUI and ADO integration require Windows")
    env=os.environ.copy()
    if a.mingw_bin:
        m=a.mingw_bin.resolve()
        env["PATH"]=str(m)+os.pathsep+env.get("PATH","")
        env["HBC_GCC"]=str(m/"gcc.exe")
    flags=["HR_DBF_BROWSE"]+["HR_DBF_DATASOURCE_"+s for s in ("GUI","VIEWS","CONTROLS","EDIT","POST","SYNC","PAGING","CELL_EDIT")]+["HR_DATASOURCE_UNIVERSAL"]
    with tempfile.TemporaryDirectory(prefix="hr-b14d5-native-") as tmp:
        d=Path(tmp); exe=d/"snapshot.exe"
        cmd=[str(a.compiler.resolve()),str(HERE/"b14d5_datasource_gui.prg"),str(exe),"--target=windows","-I"+str(ROOT/"gui")]
        cmd += ["-D"+f for f in flags]
        cmd += ["--with="+str(ROOT/"gui"/(m+".prg")) for m in ("adoconnection","dbftable","datasource","classes","dbcontrols","dbbrowse","datasource_snapshot")]
        b=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
        assert b.returncode==0,(b.stdout,b.stderr)
        pe=exe.read_bytes()
        off,=struct.unpack_from("<I",pe,60)
        assert pe[:2]==b"MZ" and pe[off:off+6]==b"PE\0\0\x64\x86"
        if a.compile_only:
            print("PASS B14D5 combined flags and COM PE64 compilation (execution pending)")
            return
        r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
        assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
        assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
        print("PASS B14D5 native GUI and disconnected ADODB.Recordset (no SQL server)")
if __name__=="__main__": main()
