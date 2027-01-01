"""Native V0054A read-only metadata, multi-area, class and rejection tests."""
import argparse, os, pathlib, subprocess, tempfile
from check_b16d_export import data, run, norm
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--compiler',type=pathlib.Path,required=True)
    p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args();hbc=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','')
        os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    original=data()
    with tempfile.TemporaryDirectory(prefix='hr-v54a-') as tmp:
        d=pathlib.Path(tmp)
        for name in ('first.dbf','second.dbf'):(d/name).write_bytes(original)
        exe=d/('test.exe' if os.name=='nt' else 'test')
        run([hbc,str(P/'v0054a_rddinfo.prg'),str(exe),*flags],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['EMPTY 0 0 .T. .dbf .ntx','FIRST FIRST DBFNTX DBFNTX 1 2',
          'EXPLICIT .cdx .ntx .T. .F. .F.','CHANGE DBFNTX .cdx DBFNTX 1 2',
          'SECOND SECOND DBFCDX 2 1','BACK FIRST DBFNTX 1 2 FIRST','CLOSED 0 0 .cdx FIRST'],got
        opts=['-DHR_DBF_ONLY','-DHR_DBF_RDDINFO','-I'+str(ROOT/'gui'),'--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')]
        run([hbc,str(P/'v0054a_rddinfo_class.prg'),str(exe),*flags,*opts],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['OPEN .T. .T.','CLASS FIRST DBFNTX .ntx 2 2','SECOND SECOND DBFCDX .cdx 2','CLOSED 0 0 .T. 2'],got
        bad=d/'bad.prg'
        for call in ('Dbf(1)','DbDriver(1)','RddInfo()','RddInfo("1")','RddInfo(5,".xyz")','RddInfo(5,NIL,1)','RddInfo(5,NIL,NIL,1)'):
            bad.write_text('FUNCTION Main()\n ? '+call+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(bad),str(exe),*flags],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        for call,msg in [('RddInfo(999)','unsupported read-only selector'),('RddInfo(-1)','unsupported read-only selector'),('RddInfo(5,NIL,"BAD")','driver must be DBFNTX or DBFCDX')]:
            bad.write_text('FUNCTION Main()\n ? '+call+'\nRETURN NIL\n')
            run([hbc,str(bad),str(exe),*flags],d)
            r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0 and msg in r.stderr,(call,r.stdout,r.stderr)
        assert all((d/n).read_bytes()==original for n in ('first.dbf','second.dbf'))
    print('PASS V0054A native metadata and class, immutable DBFs')
if __name__=='__main__':main()
