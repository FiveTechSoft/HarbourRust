"""B16C native: insertion order, relation ownership/closure, work areas and class."""
import argparse, os, pathlib, subprocess, tempfile
from check_b10 import fixtures
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]

def lines(s):
    return [' '.join(x.split()) for x in s.splitlines() if x.strip()]

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--compiler',type=pathlib.Path,required=True)
    p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args()
    compiler=str(a.compiler.resolve());env=os.environ.copy()
    if a.mingw_bin:
        env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
        env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    target='windows' if os.name=='nt' else 'linux'
    flags=['--target='+target]+(['--external-as'] if target=='linux' else [])
    with tempfile.TemporaryDirectory(prefix='hr-b16c-relation-') as tmp:
        d=pathlib.Path(tmp);fixtures(d)
        def checked(cmd):
            r=subprocess.run(cmd,cwd=d,env=env,capture_output=True,text=True,timeout=180)
            assert r.returncode==0,(cmd,r.returncode,r.stdout,r.stderr)
            return r.stdout
        def program(name,opts=()):
            exe=d/(name+('.exe' if os.name=='nt' else ''))
            checked([compiler,str(P/(name+'.prg')),str(exe),*flags,*opts])
            return checked([str(exe)])
        program('b16c_relation_setup')
        persisted={f.name:f.read_bytes() for f in d.iterdir() if f.suffix.lower() in ('.dbf','.ntx','.cdx')}
        output=program('b16c_relations');print(output,end='')
        expected=['CLOSED 0 0','FIRST key 3 NUM 2 Key 4','BOUNDS 0 0 0 0',
                  'CURSOR 1 1 2 1 2','COUNTS 3','LOCAL 0 0','ALIAS key 2 3 2',
                  'REMOVE NUM 2 Key 4 0 0','OWN key','REOPEN NUM 2 Key 4 KEY 3',
                  'SYNC 1 2 1 2 1','REPLACE KEY 4 0 0 1','CLEAR 0 0 0 key','END 0 0 key']
        assert lines(output)==expected,(lines(output),expected)
        output=program('b16c_relations_class',['-I'+str(ROOT/'gui'),'-DHR_DBF_ONLY',
                                               '--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')])
        print(output,end='')
        assert lines(output)==['CLOSED 0 0','ATTACH .T.','META NUM 2 2 1','MISSING 0 0 2','DETACH 0 0 2 NUM'],output
        for call in ('DbRelation()','DbRelation("1")','DbRelation(1,2)','DbRSelect()','DbRSelect(1.5)','DbRSelect(1,2)'):
            prg=d/'invalid.prg';prg.write_text('FUNCTION Main()\n   ? '+call+'\nRETURN NIL\n')
            r=subprocess.run([compiler,str(prg),str(d/'invalid.s'),*flags],cwd=d,env=env,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0 and 'relation ordinal' in r.stderr,(call,r.stdout,r.stderr)
        assert persisted and all((d/name).read_bytes()==value for name,value in persisted.items()),'relation query changed persisted files'
    print('PASS B16C relation metadata: NTX/CDX, ordinal ordering, readonly bytes, area/cursor, class ownership and invalid argument rejection')
if __name__=='__main__':main()
