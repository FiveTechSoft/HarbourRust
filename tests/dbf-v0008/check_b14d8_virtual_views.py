"""Windows virtual DBF integration: native owner-data list, actual DBF."""
import argparse, os, struct, subprocess, tempfile, time
from pathlib import Path
from check_b14d4_datasource_paging import fixtures, ROOT, normalized
HERE=Path(__file__).resolve().parent
EXPECTED="""
OPEN .T. .T.
MODE .T. .T.
BIND .T. .T. 1000000 1000000
READ 000001 000000 777777 .T.
GOTO .T. 1000000 999999 999999
SEL .T. 123457 123456 123456
EOF .T. .T. .T. -1 -1
BACK .T. 1000000 999999
NO_EDIT .F. .F. -1
UNBIND 0 0 .T.
"""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=Path)
    p.add_argument("--mingw-bin",type=Path)
    p.add_argument("--compile-only",action="store_true")
    p.add_argument("--all-features",action="store_true",help="Also link D5 universal, D6 double-click and D7 extended cell mode")
    a=p.parse_args()
    if os.name!="nt" and not a.compile_only: p.error("native GUI requires Windows")
    env=os.environ.copy()
    if a.mingw_bin:
        m=a.mingw_bin.resolve()
        env["PATH"]=str(m)+os.pathsep+env.get("PATH","")
        env["HBC_GCC"]=str(m/"gcc.exe")
    flags=["HR_DBF_ONLY","HR_DBF_BROWSE"]+["HR_DBF_DATASOURCE_"+s for s in ("GUI","VIEWS","CONTROLS","EDIT","POST","SYNC","PAGING","CELL_EDIT","VIRTUAL")]
    modules=["adoconnection","dbftable","datasource","classes","dbcontrols","dbbrowse"]
    if a.all_features:
        flags.remove("HR_DBF_ONLY")
        flags += ["HR_DATASOURCE_UNIVERSAL","HR_DBF_DATASOURCE_DBLCLICK","HR_DBF_DATASOURCE_EXTENDED_CELLS"]
        modules.append("datasource_snapshot")
    with tempfile.TemporaryDirectory(prefix="hr-b14d8-native-") as tmp:
        d=Path(tmp);exe=d/"virtual.exe"
        cmd=[str(a.compiler.resolve()),str(HERE/"b14d8_virtual_views.prg"),str(exe),"--target=windows","-I"+str(ROOT/"gui")]
        cmd += ["-D"+f for f in flags]
        cmd += ["--with="+str(ROOT/"gui"/(m+".prg")) for m in modules]
        b=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
        assert b.returncode==0,(b.stdout,b.stderr)
        pe=exe.read_bytes();off,=struct.unpack_from("<I",pe,60)
        assert pe[:2]==b"MZ" and pe[off:off+6]==b"PE\0\0\x64\x86"
        if a.compile_only:
            print("PASS B14D8 native virtual views PE64 compile-only (execution pending)")
            return
        orig=fixtures()
        # KEY has width 6. Use 999999 and 000000 at last two positions.
        head=bytearray(orig["empty.dbf"][:-1]);struct.pack_into("<I",head,4,1000000)
        orig["large.dbf"]=bytes(head)+b"".join(f" {i%1000000:06d}".encode() for i in range(1,1000001))+b"\x1a"
        for name,data in orig.items(): (d/name).write_bytes(data)
        start=time.perf_counter()
        r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=120)
        elapsed=time.perf_counter()-start
        assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
        assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
        for name,data in orig.items():assert (d/name).read_bytes()==data
        print(f"PASS B14D8 native virtual views (1,000,000 rows, on-demand cells, selection, no bulk materialization; {elapsed:.3f}s)")
if __name__=="__main__":main()
