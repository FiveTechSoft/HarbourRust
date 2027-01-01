"""Canonical calls, hbc natively plus Harbour 3.0, RDD static and DLL."""
import argparse, os, pathlib, subprocess, tempfile
from check_b10 import table
from check_b12a import ROWS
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
    expected='MAIN 1 MAIN 1 8 .T. 3 3 U U B D 5 3 1 .T. 7 2 5 5 .F. .T. 5 B 7 D 8'
    with tempfile.TemporaryDirectory(prefix='hr-b12a-prg-') as t:
        for engine in engines:
            d=pathlib.Path(t)/engine;d.mkdir();(d/'work.dbf').write_bytes(table(ROWS))
            exe=d/('test.exe' if os.name=='nt' else 'test')
            src=P/'b12a_orders.prg'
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
            print('PASS B12A PRG',engine)
        d=pathlib.Path(t)
        for call in ('OrdScope()','OrdScope("X")','OrdScope(0,"A","B")','OrdKeyCount(1,2,3)','OrdKeyNo(1,2,3)','OrdKeyGoto()','OrdName(1,2,3)','OrdNumber(1,2,3)'):
            bad=d/'bad.prg';bad.write_text('FUNCTION Main()\n   '+call+'\nRETURN NIL\n')
            r=subprocess.run([str(a.compiler.resolve()),str(bad),str(d/'bad.exe'),'--target='+target],cwd=d,env=env,capture_output=True,text=True,timeout=180)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        print('PASS B12A invalid argument forms rejected')
if __name__=='__main__':main()
