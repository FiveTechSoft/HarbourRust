"""Actual PRG compilation, optionally Harbour and both external RDD modes."""
import argparse, os, pathlib, subprocess, tempfile
from check_b11 import fixtures, number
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
    with tempfile.TemporaryDirectory(prefix='hr-b11-prg-') as t:
        for engine in engines:
            d=pathlib.Path(t)/engine;d.mkdir();fixtures(d)
            exe=d/('test.exe' if os.name=='nt' else 'test')
            src=P/'b11_commit.prg'
            if engine=='harbour':
                cmd=[str(a.hbmk2.resolve()),str(src),'-gtstd','-o'+str(exe)]
            else:
                cmd=[str(a.compiler.resolve()),str(src),str(exe),'--target='+target]
                if engine!='native':cmd+=['--harbour-rdd','--harbour-dir='+str(a.harbour.resolve())]
                if engine=='dll':cmd+=['--harbour-dll']
            subprocess.run(cmd,cwd=d,env=env,check=True,timeout=180)
            r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=30)
            assert r.returncode==0 and not r.stderr,(engine,r.returncode,r.stdout,r.stderr)
            assert ' '.join(r.stdout.split())=='2 3 2 1 2 22 33',(engine,r.stdout)
            assert number(d/'ntx.dbf',2)==22 and number(d/'cdx.dbf',3)==33
            print('PASS B11 PRG',engine)
        d=pathlib.Path(t)
        bad=d/'bad.prg';bad.write_text('FUNCTION Main()\n   dbCommitAll(1)\nRETURN NIL\n')
        r=subprocess.run([str(a.compiler.resolve()),str(bad),str(d/'bad.exe'),'--target='+target],cwd=d,env=env,capture_output=True,text=True,timeout=180)
        assert r.returncode!=0 and 'takes no arguments' in (r.stdout+r.stderr),(r.returncode,r.stdout,r.stderr)
        print('PASS B11 invalid argument rejected')
if __name__=='__main__':main()
