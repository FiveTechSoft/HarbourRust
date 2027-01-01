"""Native DBF header/date, NetErr, recoverable contention, class and data integrity."""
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
    original=bytearray(data());original[1:4]=bytes([126,1,3]);blank=bytearray(data());blank[1:4]=b'\0'*3
    with tempfile.TemporaryDirectory(prefix='hr-v54c-') as tmp:
        d=pathlib.Path(tmp)
        (d/'first.dbf').write_bytes(original)
        for name in ('second.dbf','third.dbf'):(d/name).write_bytes(blank)
        exe=d/('test.exe' if os.name=='nt' else 'test')
        run([hbc,str(P/'v0054c_neterr.prg'),str(exe),*flags],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['EMPTY 0 .T. .F.','FLAG .F. .T. .T. .T. .F.','FIRST 161 20260103 .F. 1 2','CONFLICT .F. .T. 1 2 FIRST','SECOND .T. .F. 2 .T.','APPENDFAIL .F. .T. 2 1','LOCK .T. .T.','APPENDOK .T. .F. 3','BACK FIRST 2 20260103','CLOSED 0 .T. .F.'],got
        actual=(d/'second.dbf').read_bytes()
        assert int.from_bytes(actual[4:8],'little')==3
        assert actual[161:201]==blank[161:201] and actual[201:221]==b' '*20,actual
        opts=['-DHR_DBF_ONLY','-DHR_DBF_NETERR','-I'+str(ROOT/'gui'),'--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')]
        run([hbc,str(P/'v0054c_neterr_class.prg'),str(exe),*flags,*opts],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['OPEN .T. .T.','CLASS 161 .T. .T. 2','FLAG .F. .T. .T. .F.','CLOSED 0 .T. 2'],got
        bad=d/'bad.prg'
        for call in ('Header(1)','LUpdate(1)','NetErr(1)','NetErr(.T.,.F.)','HrDbTryAppend(1)','HrDbTryUseArea(.F.,"DBFNTX","first.dbf")'):
            bad.write_text('FUNCTION Main()\n ? '+call+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(bad),str(exe),*flags],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        # Existing fail-fast operations and unexpected I/O errors remain fatal.
        for body in ('dbUseArea(.T.,"DBFNTX","first.dbf","FIRST",.F.,.T.)\n dbUseArea(.T.,"DBFNTX","first.dbf","OTHER",.F.,.T.)',
                     'HrDbTryUseArea(.T.,"DBFNTX","missing.dbf")',
                     'dbUseArea(.T.,"DBFNTX","third.dbf","THIRD",.T.,.F.)\n dbAppend()'):
            bad.write_text('FUNCTION Main()\n '+body+'\nRETURN NIL\n')
            run([hbc,str(bad),str(exe),*flags],d)
            r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(body,r.stdout,r.stderr)
        assert (d/'first.dbf').read_bytes()==original and (d/'third.dbf').read_bytes()==blank
    print('PASS V0054C metadata, NetErr, contention, class and byte integrity')
if __name__=='__main__':main()
