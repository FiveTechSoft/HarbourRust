"""B16C default-driver API and optional native USE syntax.
Synthetic DBFs only; native Linux/Windows. No real Harbour VM certification.
"""
from pathlib import Path
import argparse, os, subprocess, tempfile
from check_b16b1_orders import data, run
P=Path(__file__).resolve().parent

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--compiler',type=Path,required=True)
    p.add_argument('--mingw-bin',type=Path)
    a=p.parse_args()
    hbc=str(a.compiler.resolve());env=os.environ.copy()
    target='windows' if os.name=='nt' else 'linux'
    if a.mingw_bin:
        env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
        env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    opts=['--target='+target]+(['--external-as'] if target=='linux' else [])
    expected=[
      'INITIAL DBFNTX DBFNTX',
      'FIRST DBFNTX FIRST 1',
      'SET DBFNTX DBFCDX DBFNTX DBFNTX',
      'SECOND DBFCDX SECOND 2 .T.',
      'THIRD DBFNTX THIRD 3 DBFCDX',
      'DYNAMIC DBFNTX DYNAMIC 4 DBFCDX',
      'OMITTED DBFCDX FIRST .T. .T.',
      'SHORT DBFCDX FIRST .F. .F.',
      'RESTORE DBFCDX DBFNTX DBFNTX DBFNTX',
      'EMPTY DBFNTX FIRST 1',
      'CLOSED DBFNTX .F. DBFNTX',
    ]
    with tempfile.TemporaryDirectory(prefix='hr-b16c-driver-') as tmp:
        d=Path(tmp); fixtures={name+'.dbf':data() for name in ('first','second','third','fourth')}
        for name,raw in fixtures.items():(d/name).write_bytes(raw)
        exe=d/('test.exe' if os.name=='nt' else 'test')
        run([hbc,str(P/'b16c_drivers.prg'),str(exe),*opts],d,env)
        output=run([str(exe)],d,env)
        print(output,end='')
        assert [' '.join(x.split()) for x in output.splitlines() if x.strip()]==expected,output
        # Invalid driver string is rejected before opening/writing; the
        # previous-default setters above intentionally make unknown name a no-op.
        bad=d/'bad.prg'
        bad.write_text('FUNCTION Main()\n LOCAL cDriver := "UNKNOWN"\n dbUseArea(.T.,cDriver,"first.dbf")\nRETURN NIL\n')
        run([hbc,str(bad),str(exe),*opts],d,env)
        r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=30)
        assert r.returncode!=0 and 'driver must be DBFNTX or DBFCDX' in r.stderr,r
        for expr in ('RddSetDefault(3)','DbSetDriver("DBFNTX","DBFCDX")',
                     'dbUseArea(.T.,"UNKNOWN","first.dbf")',
                     'dbUseArea(.T.,.T.,"first.dbf")','dbUseArea(.T.,"DBFNTX",3)',
                     'dbUseArea(.T.,"DBFNTX","first.dbf",1)',
                     'dbUseArea(.T.,"DBFNTX","first.dbf","F",1)',
                     'dbUseArea(.T.,"DBFNTX")'):
            bad.write_text('FUNCTION Main()\n ? '+expr+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(bad),str(d/'bad.s'),*opts],cwd=d,env=env,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(expr,r.stdout,r.stderr)
        assert all((d/name).read_bytes()==raw for name,raw in fixtures.items())
        print('PASS B16C default driver, explicit/optional opens, aliases and immutable DBF fixtures')
if __name__=='__main__':main()
