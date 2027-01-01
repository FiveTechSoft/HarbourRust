"""Compiler + real Harbour independent and optional RDD static/DLL gates."""
import argparse, os, pathlib, subprocess, tempfile
from check_b11b import fixtures
from check_b11 import number
P=pathlib.Path(__file__).resolve().parent
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--compiler',required=True,type=pathlib.Path)
    p.add_argument('--hbmk2',type=pathlib.Path)
    p.add_argument('--harbour',type=pathlib.Path)
    p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args()
    env=os.environ.copy()
    if a.mingw_bin:
        env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
        env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    target='windows' if os.name=='nt' else 'linux'
    engines=['native']+(['harbour'] if a.hbmk2 else [])+(['static','dll'] if a.harbour else [])
    expected='.T. .T. .T. 1 2 2 5 99 2 5 1 0 .T. 0'
    with tempfile.TemporaryDirectory(prefix='hr-b11b-prg-') as t:
        for engine in engines:
            d=pathlib.Path(t)/engine;d.mkdir();fixtures(d)
            exe=d/('test.exe' if os.name=='nt' else 'test')
            src=P/'b11b_locks.prg'
            if engine=='harbour':
                cmd=[str(a.hbmk2.resolve()),str(src),'-gtstd','-o'+str(exe)]
            else:
                cmd=[str(a.compiler.resolve()),str(src),str(exe),'--target='+target]
                if engine!='native':cmd+=['--harbour-rdd','--harbour-dir='+str(a.harbour.resolve())]
                if engine=='dll':cmd+=['--harbour-dll']
            subprocess.run(cmd,cwd=d,env=env,check=True,timeout=180)
            r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=30)
            assert r.returncode==0 and not r.stderr,(engine,r.returncode,r.stdout,r.stderr)
            assert ' '.join(r.stdout.split())==expected,(engine,r.stdout,expected)
            assert number(d/'peer.dbf',3)==99
            print('PASS B11B PRG',engine)
        for call,diagnostic in [('dbRLock()','expects one integer record number'),('dbRUnlock("X")','expects one integer record number'),('dbRLockList(1)','takes no arguments')]:
            d=pathlib.Path(t);bad=d/'bad.prg';bad.write_text('FUNCTION Main()\n   '+call+'\nRETURN NIL\n')
            r=subprocess.run([str(a.compiler.resolve()),str(bad),str(d/'bad.exe'),'--target='+target],cwd=d,env=env,capture_output=True,text=True,timeout=180)
            assert r.returncode!=0 and diagnostic in (r.stdout+r.stderr),(call,r.returncode,r.stdout,r.stderr)
        print('PASS B11B invalid arguments rejected')
if __name__=='__main__':main()
