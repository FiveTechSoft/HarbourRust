"""Core B14D5 gate; Linux x64 or Windows x64, no GUI/COM needed."""
import argparse, os, subprocess, tempfile, time
from pathlib import Path
from check_b14a_browse_grid import normalized
from check_b14d1_datasource_post import make_table
ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
EXPECTED = """
ARRAY .T. ARRAY 2 2 FIELD2
FIRST 1 ANA |x:|
COPY ANA
NEXT .T. 2 BETA 0
EOF .T. .T. .T.
BACK .T. 2 BETA
BAD .F. 2 BETA
WRITE .F. .F. .F. .F.
WIRE .T. ADO NAME a|:b .T.
BAD_WIRE .F. a|:b
DBF .T. .T. WORK A 2
DBF_NEXT .T. B
EMPTY .T. .T. .T. 0 .T.
UNBOUND .F. .T.
"""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=Path)
    p.add_argument("--mingw-bin",type=Path)
    p.add_argument("--compile-only",action="store_true")
    a=p.parse_args()
    target="windows" if os.name=="nt" or a.compile_only else "linux"
    env=os.environ.copy()
    if a.mingw_bin:
        env["PATH"]=str(a.mingw_bin.resolve())+os.pathsep+env.get("PATH","")
        env["HBC_GCC"]=str(a.mingw_bin.resolve()/"gcc.exe")
    with tempfile.TemporaryDirectory(prefix="hr-b14d5-core-") as t:
        d=Path(t); dbf=make_table([("A","ONE",True,1),("B","TWO",False,2)])
        (d/"work.dbf").write_bytes(dbf)
        exe=d/("core.exe" if target=="windows" else "core")
        cmd=[str(a.compiler.resolve()),str(HERE/"b14d5_snapshot.prg"),str(exe),"--target="+target,"-DHR_DBF_ONLY","-DHR_DBF_DATASOURCE_EDIT","-DHR_DATASOURCE_UNIVERSAL","-I"+str(ROOT/"gui")]
        if target=="linux": cmd.append("--external-as")
        cmd += ["--with="+str(ROOT/"gui"/(m+".prg")) for m in ("adoconnection","dbftable","datasource","datasource_snapshot")]
        built=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
        assert built.returncode==0,(built.stdout,built.stderr)
        if a.compile_only:
            assert exe.read_bytes()[:2]==b"MZ"
            print("PASS B14D5 core PE64 compile-only")
            return
        start=time.perf_counter()
        ran=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
        elapsed=time.perf_counter()-start
        assert ran.returncode==0 and not ran.stderr,(ran.returncode,ran.stdout,ran.stderr)
        assert normalized(ran.stdout)==normalized(EXPECTED),(ran.stdout,EXPECTED)
        assert (d/"work.dbf").read_bytes()==dbf
        print(f"PASS B14D5 core (snapshot, bounds, null, read-only, DBF rebind, bytes) {elapsed:.3f}s")
if __name__=="__main__": main()
