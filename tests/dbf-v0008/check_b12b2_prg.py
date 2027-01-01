"""Native PRG, Harbour 3.0 oracle and static/DLL RDD; native filter text gate."""
import argparse, os, pathlib, subprocess, tempfile
from check_b10 import table
from check_b12a import ROWS
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
def make_data(d):
    raw=bytearray(table(ROWS));raw[1:4]=bytes([126,12,28]);(d/'meta.dbf').write_bytes(raw)
    (d/'other.dbf').write_bytes(fixture([('AMOUNT','N',10,2),('DAY','D',8,0)],[(b'     12.50',b'20261228')]))
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--compiler',required=True,type=pathlib.Path)
    p.add_argument('--hbmk2',type=pathlib.Path)
    p.add_argument('--harbour',type=pathlib.Path)
    p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args();env=os.environ.copy()
    if a.mingw_bin:
        env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
        env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    target='windows' if os.name=='nt' else 'linux'
    engines=['native']+(['harbour'] if a.hbmk2 else [])+(['static','dll'] if a.harbour else [])
    expected='3 3 A KEY C 2 0 NUM N 5 0 ACTIVE L 1 0 DBFNTX .T. 129 9 META 3 .T. .F. D 0 0 .T. 1 0 A A .T. .T. .T. KEY 5 DBFCDX .T. .F.'
    def compile_run(d,src,engine,want):
        make_data(d);exe=d/('test.exe' if os.name=='nt' else 'test')
        if engine=='harbour':cmd=[str(a.hbmk2.resolve()),str(src),'-gtstd','-o'+str(exe)]
        else:
            cmd=[str(a.compiler.resolve()),str(src),str(exe),'--target='+target]
            if engine!='native':cmd+=['--harbour-rdd','--harbour-dir='+str(a.harbour.resolve())]
            if engine=='dll':cmd+=['--harbour-dll']
        subprocess.run(cmd,cwd=d,env=env,check=True,timeout=180)
        r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=30)
        assert r.returncode==0 and not r.stderr,(engine,r.returncode,r.stdout,r.stderr)
        assert ' '.join(r.stdout.split())==want,(engine,r.stdout,want)
    with tempfile.TemporaryDirectory(prefix='hr-b12b2-prg-') as t:
        for engine in engines:
            d=pathlib.Path(t)/engine;d.mkdir()
            compile_run(d,P/'b12b2_metainfo.prg',engine,expected)
            print('PASS B12B2 PRG',engine)
        d=pathlib.Path(t)/'filter';d.mkdir()
        compile_run(d,P/'b12b2_filter.prg','native','ACTIVE ACTIVE RecNo() > 0 0 0 ACTIVE')
        print('PASS B12B2 native filter PRG')
        d=pathlib.Path(t)
        for call in ('DbStruct(1)','DbFilter(1)','RddName(1)','RddList("FULL")','RddList(1,2)','DbInfo()','DbInfo("X")','DbInfo(36,.T.)'):
            bad=d/'bad.prg';bad.write_text('FUNCTION Main()\n  '+call+'\nRETURN NIL\n')
            r=subprocess.run([str(a.compiler.resolve()),str(bad),str(d/'bad.exe'),'--target='+target],cwd=d,env=env,capture_output=True,text=True,timeout=180)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        print('PASS B12B2 invalid argument forms rejected')
if __name__=='__main__':main()
