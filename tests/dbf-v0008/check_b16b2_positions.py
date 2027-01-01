"""V0044 NTX/CDX logical key position and count, focused native tests."""
import argparse, os, pathlib, subprocess, tempfile
from check_b08_b09_v0013 import fixture
from check_b16b1_orders import run
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]

def data():
    rows=[(b'C ',b'      30'),(b'A ',b'      10'),(b'A ',b'      20'),
          (b'B ',b'      40'),(b'D ',b'      50')]
    raw=bytearray(fixture([('KEY','C',2,0),('NUM','N',8,0)],rows))
    raw[33+64+3*11]=ord('*')
    return bytes(raw)

def normalized(text):
    return [' '.join(x.split()) for x in text.splitlines() if x.strip()]

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--compiler',type=pathlib.Path,required=True)
    p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args();hbc=str(a.compiler.resolve());env=os.environ.copy()
    target='windows' if os.name=='nt' else 'linux'
    if a.mingw_bin:
        env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
        env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+target]+(['--external-as'] if target=='linux' else [])
    expected=[
        'CLOSED 0 0','NATURAL 5 2 5 1 5 0 2',
        'SCOPED 3 2 4 3 ALPHA 1','INVALID 0 0 0 0',
        'DELETED 2 1 4 3 1','FILTER 1 1 2 1 2 1 ALPHA 1',
        'EXCLUDED 0 0 1 ALPHA 2','DYNAMIC 3 0',
        'NAVIGATE .T. 1 2 4 .F. 1 AMOUNT','FOUND .T. 4 4 .T. 1 .F. .F.',
        'EOF 5 0 0 .T. 6']
    with tempfile.TemporaryDirectory(prefix='hr-b16b2-') as tmp:
        d=pathlib.Path(tmp)
        for mode in ['NTX','CDX','CLASS']:
            sub=d/mode;sub.mkdir()
            for name in ('work.dbf','other.dbf'):(sub/name).write_bytes(data())
            exe=sub/('test.exe' if os.name=='nt' else 'test')
            source=P/'b16b2_positions.prg';opts=[]
            if mode=='CDX':opts+=['-DHR_B16B2_CDX']
            if mode=='CLASS':
                source=P/'b16b2_class.prg'
                opts+=['-I'+str(ROOT/'gui'),'-DHR_DBF_ONLY','--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')]
            if mode!='CLASS':
                producer=sub/('producer.exe' if os.name=='nt' else 'producer')
                run([hbc,str(source),str(producer),*flags,*opts,'-DHR_B16B2_CREATE'],sub,env)
                run([str(producer)],sub,env)
                images={f.name:f.read_bytes() for f in sub.iterdir() if f.suffix in ('.dbf','.ntx','.cdx')}
            run([hbc,str(source),str(exe),*flags,*opts],sub,env)
            output=run([str(exe)],sub,env);print(output)
            want=expected if mode!='CLASS' else ['CLOSED 0 0','OTHER .T.','WORK .T.','QUERY 5 3 4 5 .T.','INVALID 0 .T.']
            assert output.split()==" ".join(want).split(),(mode,normalized(output),want)
            for name in ('work.dbf','other.dbf'):
                before=data();after=(sub/name).read_bytes()
                if mode=='CDX' and name=='work.dbf':
                    assert after[:28]==before[:28] and after[29:]==before[29:] and after[28]==1
                else:assert before==after,(mode,name,'DBF changed')
            if mode!='CLASS':
                assert all((sub/name).read_bytes()==raw for name,raw in images.items()),(mode,'query changed DBF or index bytes')
            print('PASS B16B2',mode,'key count/number, focus and cursor preservation')
        for call in ('OrdKeyCount(.T.)','OrdKeyNo(2.5)','OrdKeyCount(1,"a")','OrdKeyNo(1,NIL,.T.)'):
            bad=d/'bad.prg';bad.write_text('FUNCTION Main()\n   ? '+call+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(bad),str(d/'bad.s'),*flags],cwd=d,env=env,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        print('PASS B16B2 invalid typed selector probes')
if __name__=='__main__':main()
