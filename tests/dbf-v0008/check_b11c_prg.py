"""Actual PRG compilation, optionally Harbour and both external RDD modes."""
import argparse, os, pathlib, subprocess, tempfile
from check_b10 import table
from check_b11 import number
from check_b11c import ROWS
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
    with tempfile.TemporaryDirectory(prefix='hr-b11c-prg-') as t:
        # Canonical Harbour calls in every engine; the previous hbc aliases
        # are tested separately in each hbc backend (not in real Harbour).
        cases=[(engine,False) for engine in engines]+[(engine,True) for engine in engines if engine!='harbour']
        for engine,aliases in cases:
            d=pathlib.Path(t)/(engine+('_aliases' if aliases else ''));d.mkdir();(d/'maint.dbf').write_bytes(table(ROWS))
            exe=d/('test.exe' if os.name=='nt' else 'test')
            src=P/'b11c_maintenance.prg'
            if aliases:
                variant=d/'aliases.prg'
                variant.write_text(src.read_text().replace('__dbPack()', 'dbPack()').replace('__dbZap()', 'dbZap()'))
                src=variant
            if engine=='harbour':
                cmd=[str(a.hbmk2.resolve()),str(src),'-gtstd','-o'+str(exe)]
            else:
                cmd=[str(a.compiler.resolve()),str(src),str(exe),'--target='+target]
                if engine!='native':cmd+=['--harbour-rdd','--harbour-dir='+str(a.harbour.resolve())]
                if engine=='dll':cmd+=['--harbour-dll']
            subprocess.run(cmd,cwd=d,env=env,check=True,timeout=180)
            r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=30)
            assert r.returncode==0 and not r.stderr,(engine,r.returncode,r.stdout,r.stderr)
            assert ' '.join(r.stdout.split())=='3 .T. 2 40 .T. 3 .T. 1 0 .T. 0 1 .T. 77',(engine,r.stdout)
            assert int.from_bytes((d/'maint.dbf').read_bytes()[4:8],'little')==1 and number(d/'maint.dbf',1)==77
            print('PASS B11C PRG',engine,'aliases' if aliases else 'canonical')
        d=pathlib.Path(t)
        for call in ('dbPack(1)','dbZap(1)','__dbPack(1)','__dbZap(1)','OrdListRebuild(1)'):
            bad=d/'bad.prg';bad.write_text('FUNCTION Main()\n   '+call+'\nRETURN NIL\n')
            r=subprocess.run([str(a.compiler.resolve()),str(bad),str(d/'bad.exe'),'--target='+target],cwd=d,env=env,capture_output=True,text=True,timeout=180)
            assert r.returncode!=0 and 'takes no arguments' in (r.stdout+r.stderr),(call,r.returncode,r.stdout,r.stderr)
        print('PASS B11C invalid arguments rejected')
if __name__=='__main__':main()
