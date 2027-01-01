"""Native V0055A delimited export: exact CSV, RDD view, class, data integrity."""
import argparse,csv,io,os,pathlib,struct,subprocess,tempfile
from check_b16d_export import run,norm
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
FIELDS=[('KEY','C',1,0),('LABEL','C',12,0),('NUM','N',9,2),('FLT','F',7,2),('DAY','D',8,0),('ACTIVE','L',1,0)]
RECORDS=[
    (b'C',b'a,"b"'.ljust(12),b'-12.30'.rjust(9),b'0.50'.rjust(7),b'20260103',b'T'),
    (b'A',b'line\r\nnext'.ljust(12),b'1.25'.rjust(9),b'-2.00'.rjust(7),b' '*8,b'T'),
    (b'B',b'  caf\xe9'.ljust(12),b' '*9,b'.5'.rjust(7),b'20260101',b'F'),
    (b'D',b' '*12,b'+2'.rjust(9),b'-0.05'.rjust(7),b'20260228',b'T'),
]
EXPECTED=[
    b'"C","a,""b""",-12.30,0.50,20260103,T\r\n',
    b'"A","line\r\nnext",1.25,-2.00,,T\r\n',
    b'"B","  caf\xe9",0.00,0.50,20260101,F\r\n',
    b'"D","",2.00,-0.05,20260228,T\r\n',
]
def source():
    raw=bytearray(fixture(FIELDS,RECORDS))
    _,header,width=struct.unpack_from('<IHH',raw,4)
    raw[header+width]=ord('*')
    raw[29]=3
    return bytes(raw)
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--compiler',type=pathlib.Path,required=True)
    p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args();hbc=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','')
        os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    with tempfile.TemporaryDirectory(prefix='hr-v55a-') as tmp:
        d=pathlib.Path(tmp);exe=d/('test.exe' if os.name=='nt' else 'test')
        original=source()
        for name in ('work.dbf','other.dbf','cdx.dbf'):(d/name).write_bytes(original)
        ctl=fixture([('C','C',3,0)],[(b'a\0b',)])
        (d/'control.dbf').write_bytes(ctl)
        memo=bytearray(fixture([('NOTE','M',10,0)],[(b' '*10,)]));memo[0]=0x83
        (d/'memo.dbf').write_bytes(memo);(d/'memo.dbt').write_bytes(bytes([1,0,0,0,0,2])+bytes(506))
        big=fixture(FIELDS,[RECORDS[0][:-1]+(b'?',)]*600)
        (d/'big.dbf').write_bytes(big)
        run([hbc,str(P/'v0055a_csv_setup.prg'),str(exe),*flags],d);run([str(exe)],d)
        # Index creation may legitimately update CDX structure metadata.
        before={f.name:f.read_bytes() for f in d.iterdir() if f.suffix.lower() in ('.dbf','.dbt','.ntx','.cdx')}
        assert before['work.dbf']==original
        run([hbc,str(P/'v0055a_csv.prg'),str(exe),*flags],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['NONE .F.','PHYSICAL .T. 3 1 .F. .F.','DEFAULT .T.','PROTECT .F. .F. .F.',
            'INDEXED .T. 3 1','DELETED .T.','FILTERED .T. 2 .F. .F. B D','BLOCK .T. 2','DESC .T.',
            'EMPTY .T. 5 .T. .T.','CDX .T. 1','SHARED .F.','CONTROL .F. 1','MEMO .F.','GROWTH .T.'],got
        def check(name,indices):
            assert (d/name).read_bytes()==b''.join(EXPECTED[i] for i in indices),(name,(d/name).read_bytes())
        for name in ('physical.csv','computed.csv','bare.txt','function.csv'):check(name,range(4))
        check('indexed.csv',[1,2,0,3]);check('deleted.csv',[2,0,3]);check('filtered.csv',[0,3])
        check('block.csv',[2,3]);check('desc.csv',[3,0,2]);check('empty.csv',[]);check('struct.csv',[2,0,3])
        assert (d/'big.csv').read_bytes()==(EXPECTED[0][:-3]+b'F\r\n')*600
        parsed=list(csv.reader(io.StringIO((d/'physical.csv').read_bytes().decode('latin1'),newline='')))
        assert parsed==[['C','a,"b"','-12.30','0.50','20260103','T'],['A','line\r\nnext','1.25','-2.00','','T'],['B','  café','0.00','0.50','20260101','F'],['D','','2.00','-0.05','20260228','T']]
        opts=['-DHR_DBF_ONLY','-DHR_DBF_CSV','-I'+str(ROOT/'gui'),'--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')]
        run([hbc,str(P/'v0055a_csv_class.prg'),str(exe),*flags,*opts],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['OPEN .T. .T.','CLASS .T. 2 3','PROTECT .F. 2','CLOSED .F. 2'],got
        check('class.csv',range(4))
        assert all((d/name).read_bytes()==raw for name,raw in before.items())
        assert not any((d/n).exists() for n in ('none.csv','shared.csv','control.csv','memo.csv','closed.csv','missing'))
        related=d/'related.prg'
        related.write_text('FUNCTION Main()\n dbUseArea(.T.,"DBFNTX","other.dbf","OTHER",.F.,.T.)\n dbUseArea(.T.,"DBFNTX","work.dbf","WORK",.F.,.T.)\n dbSetIndex("view.ntx")\n SELECT OTHER\n SET RELATION TO KEY INTO WORK\n ? "PARENT", HrDbExportCsv("parent.csv"), Select(), RecNo()\n SELECT WORK\n ? "CHILD", HrDbExportCsv("child.csv"), Select(), RecNo()\n dbCloseAll()\nRETURN NIL\n')
        run([hbc,str(related),str(exe),*flags],d)
        got=run([str(exe)],d);print(got)
        assert norm(got)==['PARENT .F. 1 1','CHILD .F. 2 1'],got
        assert not any((d/n).exists() for n in ('parent.csv','child.csv'))
        assert all((d/name).read_bytes()==raw for name,raw in before.items())
        bad=d/'bad.prg'
        for call in ('HrDbExportCsv()','HrDbExportCsv(1)','HrDbExportCsv("x.csv",.T.)','COPY TO "x.csv"','COPY TO "x.csv" DELIMITED WITH TAB','COPY TO "x.csv" FOR .T. FOR .F. DELIMITED','COPY TO "x.txt" SDF FOR .T. FOR .F.'):
            bad.write_text('FUNCTION Main()\n '+call+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(bad),str(exe),*flags],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        bad.write_text('FUNCTION Main()\n COPY TO "rejected.csv" DELIMITED\nRETURN NIL\n')
        run([hbc,str(bad),str(exe),*flags],d)
        r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=45)
        assert r.returncode!=0 and 'COPY TO DELIMITED rejected' in r.stderr
        assert not (d/'rejected.csv').exists()
    print('PASS V0055A native CSV, index/filter/scope, class, exclusive creation and byte integrity')
if __name__=='__main__':main()
