"""B16B1 native PRG, NTX/CDX tests, optional Harbour oracle and bridge modes.
Only synthetic files in temporary directories. No Windows generation here.
"""
import argparse, os, pathlib, shutil, subprocess, tempfile
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def data():
    return fixture([('KEY','C',2,0),('NUM','N',8,2),('DAY','D',8,0)],[(b'c ',b'   30.25',b'20260103'),(b'A ',b'   10.50',b'20260101'),(b'b ',b'   20.00',b'20260102')])
def run(cmd,d,env):
    r=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
    assert r.returncode==0,(r.returncode,r.stdout,r.stderr)
    return r.stdout

def main():
    p=argparse.ArgumentParser();p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);p.add_argument('--hbmk2',type=pathlib.Path);p.add_argument('--harbour',type=pathlib.Path)
    a=p.parse_args();compiler=str(a.compiler.resolve());env=os.environ.copy()
    if a.mingw_bin: env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','');env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    target='windows' if os.name=='nt' else 'linux'
    if a.harbour and target!='windows':p.error('Harbour RDD static/DLL needs Windows')
    with tempfile.TemporaryDirectory(prefix='hr-b16b1-') as tmp:
        d=pathlib.Path(tmp);(d/'work.dbf').write_bytes(data());exe=d/('test.exe' if os.name=='nt' else 'test')
        flags=['--target='+target]+(['--external-as'] if target=='linux' else [])
        run([compiler,str(P/'b16b1_orders.prg'),str(exe),*flags],d,env)
        result=run([str(exe)],d,env)
        print(result,end='')
        assert (d/'work.dbf').read_bytes()==data(),'DBF changed'
        expected=["EMPTY 0 0 0 .F. .F. U","SET U U U U 4","ALPHA 1 KEY .F. .F. C A 2",
                  "SELECT NUM DAY NUM > 0 .T. .T. 1 2","NUM N 10.50 2","DATE D 20260101 2",
                  "COMPOUND C C c .T. .T. 1","EOF .T. U 4","REBUILD U 4","CLEAR U 0 0 U",
                  "SAVED UPPER(KEY)+LEFT(KEY,1) A"]
        assert [' '.join(x.split()) for x in result.splitlines() if x.strip()]==expected,(result,expected)
        print("\nPASS B16B1 NTX native typed keys, metadata, additive bags, reindex, clear and unchanged DBF")
        # Independent and production CDX, plus class wrappers and caller selection.
        for case in ('cdx','class'):
            sub=d/case;sub.mkdir()
            for name in ('work.dbf','struct.dbf','other.dbf'):(sub/name).write_bytes(data())
            opts=['-I'+str(ROOT/'gui'),'-DHR_DBF_ONLY','--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')] if case=='class' else []
            newexe=sub/exe.name
            run([compiler,str(P/f'b16b1_{case}.prg'),str(newexe),*flags,*opts],sub,env)
            output=run([str(newexe)],sub,env)
            print(output)
            expected_cdx=["CDX-C 1 KEY 0 .F. .F. A 2","CDX-N NUM N 10.50 2","CDX-D DAY D 20260101 2",
                "CDX-R U 3","CDX-CLEAR U 0 0 U","CDX-SAVED D 20260101",
                "TAG UPPER(KEY)+LEFT(KEY,1) NUM > 0 .T. .T. C c 1 2","INACTIVE 30.25 N 2 1","REOPEN C c .T. .T. 2"]
            expected_class=["CLOSED 0 .F. .F. U","OTHER .T.","WORK .T.","ORDER UPPER(KEY)+LEFT(KEY,1) NUM > 0 .T. .T. C C c .T.","SAVED C c .T."]
            assert [' '.join(x.split()) for x in output.splitlines() if x.strip()]==(expected_cdx if case=='cdx' else expected_class),output
            print('PASS B16B1',case,'native metadata, typed key and cursor/area')
            assert (sub/'work.dbf').read_bytes()==data()
            assert (sub/'other.dbf').read_bytes()==data()
            if case=='cdx':
                after=(sub/'struct.dbf').read_bytes();before=data()
                assert after[:28]==before[:28] and after[29:]==before[29:] and after[28]==1, 'Unexpected production DBF changes'
        # Common read-only cross-engine probe. Reuse files from the native
        # NTX producer, isolate each consumer, compare semantic output.
        engines=['native']+(['harbour'] if a.hbmk2 else [])+(['static','dll'] if a.harbour else [])
        expected_oracle=["CHAR 1 KEY 0 .F. .F. A 2","NUM 2 NUM N 10.50 2","DATE 3 DAY D 20260101 2"]
        for engine in engines:
            sub=d/('oracle_'+engine);sub.mkdir()
            for name in ('work.dbf','alpha.ntx','amount.ntx','dates.ntx'):shutil.copy2(d/name,sub/name)
            original={f.name:f.read_bytes() for f in sub.iterdir()}
            oracle_exe=sub/exe.name;source=P/'b16b1_oracle.prg'
            if engine=='harbour':cmd=[str(a.hbmk2.resolve()),str(source),'-gtstd','-o'+str(oracle_exe)]
            else:
                cmd=[compiler,str(source),str(oracle_exe),*flags]
                if engine!='native':cmd+=['--harbour-rdd','--harbour-dir='+str(a.harbour.resolve())]
                if engine=='dll':cmd+=['--harbour-dll']
            run(cmd,sub,env);output=run([str(oracle_exe)],sub,env)
            assert [' '.join(x.split()) for x in output.splitlines() if x.strip()]==expected_oracle,(engine,output)
            assert all((sub/name).read_bytes()==content for name,content in original.items()),engine
            print('PASS B16B1 common readonly consumer',engine)
        # Every invalid variant must be rejected before generating a program.
        for call in ('DbSetIndex()','DbSetIndex(2)','DbClearIndex(1)','DbReindex(1)','IndexOrd(1)','OrdKey(.T.)','OrdFor(1,2)','OrdIsUnique(1,2)','OrdDescend(NIL,NIL,1)','OrdKeyVal(.T.)'):
            bad=d/'bad.prg';bad.write_text('FUNCTION Main()\n   '+call+'\nRETURN NIL\n')
            r=subprocess.run([compiler,str(bad),str(d/'bad.s'),*flags],cwd=d,env=env,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        print('PASS B16B1 invalid argument probes')
if __name__=='__main__':main()
