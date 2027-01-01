"""Native V0054B field/record metadata, owned locks, class and byte integrity."""
import argparse,os,pathlib,subprocess,tempfile
from check_b16d_export import data,run,norm
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    hbc=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','')
        os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    original=data()
    with tempfile.TemporaryDirectory(prefix='hr-v54b-') as tmp:
        d=pathlib.Path(tmp)
        for name in ('first.dbf','second.dbf'):(d/name).write_bytes(original)
        exe=d/('test.exe' if os.name=='nt' else 'test')
        run([hbc,str(P/'v0054b_metadata.prg'),str(exe),*flags],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['EMPTY 0 .T. .T.','FIELDS NUM N 8 2','SIZE 20 20 20','RECORD .F. .T. 2 .T. 1','FLAGS .F. .F. 1 1','RAW 20 * 1 .T.','INVALID .T. .T. .T. .T.','EOF .T. .F. 3 20','SHARED .F. .T. .T. .F. 1','UNLOCK .F. 0','FLOCK .T. .F. .T.','CLOSED 0 20 *'],got
        opts=['-DHR_DBF_ONLY','-DHR_DBF_RECORDINFO','-I'+str(ROOT/'gui'),'--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')]
        run([hbc,str(P/'v0054b_metadata_class.prg'),str(exe),*flags,*opts],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['OPEN .T. .T.','CLASS NUM .T. 20 2 2','EXPLICIT .F. .F. 2','CLOSED .T. .T. 0 2'],got
        bad=d/'bad.prg'
        for call in ('RecSize(1)','DbFieldInfo(1)','DbFieldInfo(1,NIL)','DbFieldInfo("1",1)','DbRecordInfo()','DbRecordInfo(1,"1")','DbRecordInfo(1,1,.T.)'):
            bad.write_text('FUNCTION Main()\n ? '+call+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(bad),str(exe),*flags],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        for call,msg in [('DbFieldInfo(999,1)','DbFieldInfo unsupported read-only selector'),('DbRecordInfo(8)','DbRecordInfo unsupported read-only selector')]:
            bad.write_text('FUNCTION Main()\n ? '+call+'\nRETURN NIL\n')
            run([hbc,str(bad),str(exe),*flags],d)
            r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0 and msg in r.stderr,(call,r.stdout,r.stderr)
        assert all((d/n).read_bytes()==original for n in ('first.dbf','second.dbf'))
    print('PASS V0054B field/record metadata, locks, class and immutable DBFs')
if __name__=='__main__':main()
