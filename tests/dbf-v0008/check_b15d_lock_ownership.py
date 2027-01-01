"""B15D class ownership and real independent-process native lock contention."""
import argparse, os, pathlib, queue, struct, subprocess, tempfile, threading
from check_b11b import fixtures
from check_b11 import number
from check_b14a_browse_grid import normalized

HERE=pathlib.Path(__file__).resolve().parent
ROOT=HERE.parents[1]
EXPECTED="""
OPEN .T. .T. .T.
LOCK .T. .F. .T. .F.
INVALID .F. .F.
LIST 2 1 3 .T.
BORROW .F. .F. .F.
BORROW_SAFE 2 1 3 .T.
OWNER .T.
READONLY .F. .F. .F.
READONLY_SAFE 0 .T.
SOURCE .F. .F.
WRITE 11 .T.
INVALID_UNLOCK 2
RELEASE 1 3 .T.
CLOSE .F. .T.
"""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=pathlib.Path)
    p.add_argument("--mingw-bin",type=pathlib.Path)
    p.add_argument("--compile-only",action="store_true")
    a=p.parse_args()
    env=os.environ.copy()
    if a.mingw_bin:
        m=a.mingw_bin.resolve()
        env["PATH"]=str(m)+os.pathsep+env.get("PATH","")
        env["HBC_GCC"]=str(m/"gcc.exe")
    target="windows" if a.compile_only or os.name=="nt" else "linux"
    with tempfile.TemporaryDirectory(prefix="hr-b15d-") as tmp:
        d=pathlib.Path(tmp); fixtures(d)
        original=(d/"peer.dbf").read_bytes()
        other=(d/"other.dbf").read_bytes()
        exe=d/("owner.exe" if target=="windows" else "owner")
        cmd=[str(a.compiler.resolve()),str(HERE/"b15d_lock_ownership.prg"),str(exe),"--target="+target,
             "-I"+str(ROOT/"gui"),"-DHR_DBF_ONLY","-DHR_DBF_DATASOURCE_EDIT"]
        if target=="linux": cmd.append("--external-as")
        cmd += ["--with="+str(ROOT/"gui"/(m+".prg")) for m in ("adoconnection","dbftable","datasource")]
        b=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
        assert b.returncode==0 and exe.is_file(),(b.stdout,b.stderr)
        if target=="windows":
            pe=exe.read_bytes();off,=struct.unpack_from("<I",pe,60)
            assert pe[:2]==b"MZ" and pe[off:off+6]==b"PE\0\0\x64\x86"
        if a.compile_only:
            print("PASS B15D PE64 compile-only (native peer test pending)")
            return
        worker=d/("peer.exe" if os.name=="nt" else "peer")
        if os.name=="nt":
            cc=str(a.mingw_bin.resolve()/"gcc.exe") if a.mingw_bin else "gcc"
            ccmd=[cc,"-O2","-std=c99","-fno-builtin",str(HERE/"b11b_locks.c"),str(ROOT/"runtime/hrdbf_embedded_windows.c")]
        else:
            ccmd=["gcc","-no-pie",str(HERE/"b11b_locks.c"),str(ROOT/"generated/hrdbf_linux.s")]
        subprocess.run(ccmd+["-o",str(worker)],cwd=d,env=env,check=True,timeout=180)
        peer=subprocess.Popen([str(worker),"peer"],cwd=d,env=env,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
        def line():
            q=queue.Queue()
            threading.Thread(target=lambda:q.put(peer.stdout.readline()),daemon=True).start()
            try: return q.get(timeout=10).strip()
            except queue.Empty: raise AssertionError("peer response timed out")
        def ask(command, expected):
            peer.stdin.write(command+"\n");peer.stdin.flush()
            got=line();assert got==expected,(command,got,expected)
        try:
            assert line()=="OPEN"
            ask("r 2","LOCK 1")
            r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=30)
            assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
            assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
            ask("l 0","LIST 2")
            # Explicit unlock and Close() must make both other records available.
            ask("r 1","LOCK 1");ask("r 3","LOCK 1")
            ask("g 2","GOTO");ask("w 22","WRITE");ask("a 0","ALL")
            peer.stdin.write("q 0\n");peer.stdin.flush()
            assert peer.wait(timeout=10)==0,peer.stderr.read()
        finally:
            if peer.poll() is None: peer.kill();peer.wait(timeout=10)
        raw=(d/"peer.dbf").read_bytes()
        count,h,w=struct.unpack_from("<IHH",raw,4)
        assert count==3 and raw[32:h]==original[32:h]
        assert number(d/"peer.dbf",1)==11 and number(d/"peer.dbf",2)==22
        assert raw[h+2*w:]==original[h+2*w:]
        assert (d/"other.dbf").read_bytes()==other
        print("PASS B15D native lock audit (class ownership, borrowed unlock rejection, real peer contention, independent writes, release and area)")
if __name__=="__main__":main()
