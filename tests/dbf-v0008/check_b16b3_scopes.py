"""B16B3 dual-edge scope tests, native only; synthetic tables in temp directory."""
import argparse
import os
import pathlib
import subprocess
import tempfile

from check_b08_b09_v0013 import fixture

P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]

def data():
    rows=[('C',30.25,'20260103'),('A',10.5,'20260101'),
          ('B',-3.25,'20260102'),('BC',-3.25,'20260102'),
          ('B',20,'20260103'),('D',20,'20260104')]
    return fixture([('KEY','C',2,0),('NUM','N',8,2),('DAY','D',8,0)],
                   [(k.ljust(2).encode(),f'{n:8.2f}'.encode(),day.encode()) for k,n,day in rows])

def lines(s):
    return [' '.join(x.split()) for x in s.splitlines() if x.strip()]

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--compiler',type=pathlib.Path,required=True)
    p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args()
    compiler=str(a.compiler.resolve())
    env=os.environ.copy()
    if a.mingw_bin:
        env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
        env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    target='windows' if os.name=='nt' else 'linux'
    flags=['--target='+target]+(['--external-as'] if target=='linux' else [])
    with tempfile.TemporaryDirectory(prefix='hr-b16b3-') as tmp:
        d=pathlib.Path(tmp)
        for name in ('ntx.dbf','cdx.dbf','other.dbf'):
            (d/name).write_bytes(data())
        def checked(cmd):
            r=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
            assert r.returncode==0,(cmd,r.returncode,r.stdout,r.stderr)
            return r.stdout
        def program(name,opts=()):
            exe=d/(name+('.exe' if os.name=='nt' else ''))
            checked([compiler,str(P/(name+'.prg')),str(exe),*flags,*opts])
            return checked([str(exe)])
        program('b16b3_setup')
        original={f.name:f.read_bytes() for f in d.iterdir() if f.suffix.lower() in ('.dbf','.ntx','.cdx')}
        output=program('b16b3_scopes')
        print(output,end='')
        # Exact expected logical state; physical bytes checked separately.
        expected=['BOTH U B B 3 .T. .F. .F.', 'OWN B B','TOP 3 1','BOTTOM 4 3',
                  'SEEK .F. .T. .T. .T.','ISOLATED U U 6 .T.','INACTIVE 3 3 ZETA 4','DESC U 3',
                  'DESC-TOP BC','DESC-BOTTOM B','INACTIVE-DESC 3 1 ALPHA 4','UNCHANGED B B 3',
                  'CLEAR U U U 6 B','PERSIST B B 3','EMPTY 0 .T. .T.',
                  'NUM U -3.25 -3.25 2','NUMTOP -3.25','NUMCLEAR U 6',
                  'DAY U 20260102 20260102 2','DAYCLEAR U 6','NATURAL U U 6']
        assert lines(output)==['NTX',*expected,'CDX',*expected,'CLOSED U U'],(lines(output),expected)
        output=program('b16b3_class',['-I'+str(ROOT/'gui'),'-DHR_DBF_ONLY',
                                     '--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')])
        print(output,end='')
        assert lines(output)==['CLOSED U U','OTHER .T.','WORK .T.',
                               'SET U B B 3 .T.','GETTER U .T. .T.','CLEAR U 6 .T.','CLEARED U U'],output
        for call in ('OrdScope(2)','OrdScope(3, NIL)','OrdScope(2,.T.)','OrdScope(2,"A","B")'):
            prg=d/'invalid.prg';prg.write_text('FUNCTION Main()\n   '+call+'\nRETURN NIL\n')
            r=subprocess.run([compiler,str(prg),str(d/'invalid.s'),*flags],cwd=d,env=env,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        # Runtime type mismatch with an otherwise valid static argument.
        prg=d/'badbound.prg'
        prg.write_text('FUNCTION Main()\n   dbUseArea(.T., "DBFNTX", "ntx.dbf", "W", .F., .T.)\n   dbSetIndex("alpha.ntx")\n   OrdScope(2, 123)\nRETURN NIL\n')
        exe=d/('badbound.exe' if os.name=='nt' else 'badbound')
        checked([compiler,str(prg),str(exe),*flags])
        r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=45)
        assert r.returncode!=0 and 'OrdScope' in r.stderr,(r.returncode,r.stdout,r.stderr)
        assert original and all((d/name).read_bytes()==value for name,value in original.items()),'scope changed persisted files'
    print('PASS B16B3 NTX/CDX both bounds, typed bounds, cursor/area, per-tag isolation, class wrappers, validation and readonly bytes')
if __name__=='__main__':main()
