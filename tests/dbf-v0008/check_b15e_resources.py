"""B15E native Windows resource lifecycle, private registry tail and datasource rebind."""
import argparse, os, struct, subprocess, tempfile
from pathlib import Path
from check_b15abc_combined import FLAGS, make_table, normalized
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
EXPECTED="""
OPEN .T. .T.
BIND .T. .T.
RECYCLE .T. 161 .T. .T.
DEAD .F. .F. .F. .F.
REBIND .T. 3 .T.
STATE .F. .F. .T. .T. .T. 3
"""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=Path)
    p.add_argument("--mingw-bin",type=Path)
    p.add_argument("--compile-only",action="store_true")
    a=p.parse_args()
    if os.name!="nt" and not a.compile_only: p.error("native Windows required")
    env=os.environ.copy()
    if a.mingw_bin:
        m=a.mingw_bin.resolve()
        env["PATH"]=str(m)+os.pathsep+env.get("PATH","")
        env["HBC_GCC"]=str(m/"gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b15e-") as tmp:
        d=Path(tmp); exe=d/"resources.exe"
        orig={"work.dbf":make_table([("C","OLD",True,30),("A","TWO",False,10),("B","NEW",True,20)]),
              "other.dbf":make_table([("X","KEEP",True,88)])}
        for n,v in orig.items(): (d/n).write_bytes(v)
        cmd=[str(a.compiler.resolve()),str(HERE/"b15e_resources.prg"),str(exe),"--target=windows","-I"+str(ROOT/"gui")]
        cmd += ["-D"+f for f in FLAGS]
        cmd += ["--with="+str(ROOT/"gui"/(m+".prg")) for m in ("adoconnection","dbftable","datasource","classes","dbcontrols","dbbrowse","datasource_snapshot")]
        b=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
        assert b.returncode==0,(b.stdout,b.stderr)
        pe=exe.read_bytes();off=struct.unpack_from("<I",pe,60)[0]
        assert pe[:2]==b"MZ" and pe[off:off+6]==b"PE\0\0\x64\x86"
        if a.compile_only:
            print("PASS B15E PE64 compile-only (native execution pending)")
            return
        b=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=120)
        assert b.returncode==0 and not b.stderr,(b.returncode,b.stdout,b.stderr)
        assert normalized(b.stdout)==normalized(EXPECTED),(b.stdout,EXPECTED)
        for n,v in orig.items(): assert (d/n).read_bytes()==v,n
        print("PASS B15E native GUI (160 private forms, retired handles, automatic datasource rebind, preserved DBF bytes/area)")
if __name__=="__main__":main()
