"""V0059: exact SORT/TOTAL DBF bytes, stable ordering, sums, guards, class."""
import argparse,os,pathlib,struct,subprocess,tempfile
from check_b16d_export import run,norm
from check_b08_b09_v0013 import fixture
from check_v0053_import import records
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
FIELDS=[('KEY','C',2,0),('NUM','N',8,2),('DAY','D',8,0),('ACTIVE','L',1,0),('QTY','N',4,0)]
def row(key,num,day='20260101',active='T',qty=0):
    return (key.encode().ljust(2),str(num).encode().rjust(8),day.encode().ljust(8),active.encode(),str(qty).encode().rjust(4))
ROWS=[row('B','-1.50',qty=2),row('A','2.00',qty=3),row('A','-0.50','20260201',qty=4),row('B','1.00',qty=1),row('a','4.00',qty=7),row('A','2.00','20260301',qty=1),row('A','3.00',active='F',qty=2)]
def active_rows(items):
    return [b' '+b''.join(r) for r in items]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    hbc=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','');os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    raw=bytearray(fixture(FIELDS,ROWS));_,hdr,w=struct.unpack_from('<IHH',raw,4);raw[hdr+6*w]=ord('*');raw[29]=3
    overflow=fixture(FIELDS,[row('A','99999.99'),row('A','1.00')])
    empty=fixture(FIELDS,[])
    with tempfile.TemporaryDirectory(prefix='hr-v59-') as tmp:
        d=pathlib.Path(tmp);exe=d/('probe.exe' if os.name=='nt' else 'probe');prg=d/'probe.prg'
        tables={'source.dbf':raw,'other.dbf':empty,'overflow.dbf':overflow,'empty.dbf':empty,'locked.dbf':raw,'large.dbf':fixture(FIELDS,ROWS*350)}
        for k,v in tables.items():(d/k).write_bytes(v)
        (d/'keep.dbf').write_bytes(b'keep')
        def probe(code,expected,opts=()):
            prg.write_text(code,encoding='utf-8')
            run([hbc,str(prg),str(exe),*flags,*opts],d)
            got=run([str(exe)],d);print(got,end='')
            assert norm(got)==expected,(norm(got),expected)
        probe('''FUNCTION Main()
   LOCAL cFile := "sorted"
   ? "NONE", HrDbSortTo(cFile,"KEY")
   dbUseArea(.T.,"DBFNTX","source.dbf","SRC",.F.,.F.)
   SET DELETED ON
   dbGoTo(4)
   SORT TO (cFile) ON KEY/A, NUM/D
   ? "SORT CURSOR", RecNo(), Select(), RecCount()
   SORT TO folded ON KEY/C, NUM/A
   SORT TO "dates.dbf" ON DAY/D, ACTIVE/A
   ? "REJECT", HrDbSortTo("keep.dbf","KEY"), HrDbSortTo("bad.dbf","BAD"), HrDbSortTo("bad2.dbf","KEY,KEY"), HrDbSortTo("bad3.dbf","NUM/C"), HrDbTotalTo("bad4.dbf","KEY|KEY"), HrDbTotalTo("bad5.dbf","KEY|DAY")
   TOTAL TO "natural.dbf" ON KEY FIELDS NUM,QTY
   ? "TOTAL CURSOR", RecNo(), Select()
   INDEX ON KEY TO "groups.ntx"
   dbGoTo(4)
   ? "GROUPS", HrDbTotalTo("grouped.dbf","KEY|NUM,QTY"), RecNo()
   SET FILTER TO NUM >= 0
   ? "FILTER", HrDbSortTo("filtered.dbf","NUM")
   dbClearFilter()
   SET DELETED OFF
   ? "DELOFF", HrDbSortTo("deleted.dbf","NUM")
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","overflow.dbf","OVR",.F.,.T.)
   ? "OVERFLOW", HrDbTotalTo("overflow-total.dbf","KEY|NUM")
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","empty.dbf","EMP",.F.,.T.)
   SORT TO "zero.dbf" ON KEY
   TOTAL TO "zero-total.dbf" ON KEY FIELDS NUM
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","locked.dbf","LCK",.T.,.T.)
   ? "SHARED", HrDbSortTo("shared.dbf","KEY")
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","large.dbf","LARGE",.F.,.T.)
   ? "LARGE", HrDbSortTo("large-sort.dbf","NUM/D,KEY")
   dbCloseAll()
RETURN NIL
''',['NONE .F.','SORT CURSOR 4 1 7','REJECT .F. .F. .F. .F. .F. .F.','TOTAL CURSOR 4 1','GROUPS .T. 4','FILTER .T.','DELOFF .T.','OVERFLOW .F.','SHARED .F.','LARGE .T.'])
        expected={
            'sorted.dbf':[ROWS[j] for j in [1,5,2,3,0,4]],
            'folded.dbf':[ROWS[j] for j in [2,1,5,4,0,3]],
            'dates.dbf':[ROWS[j] for j in [5,2,0,1,3,4]],
            'natural.dbf':[ROWS[0],row('A','1.50',qty=7),ROWS[3],ROWS[4],ROWS[5]],
            'grouped.dbf':[row('A','3.50',qty=8),row('B','-0.50',qty=3),ROWS[4]],
            'filtered.dbf':[ROWS[j] for j in [3,1,5,4]],
            'deleted.dbf':[ROWS[j] for j in [0,2,3,1,5,6,4]],
            'zero.dbf':[], 'zero-total.dbf':[],
            'large-sort.dbf':sorted(ROWS*350,key=lambda r:(-float(r[1]),r[0])),
        }
        for k,v in expected.items():
            b=(d/k).read_bytes();assert records(b)==active_rows(v),(k,records(b)[:30],active_rows(v)[:30])
            _,h,wr=struct.unpack_from('<IHH',b,4)
            assert b[-1]==26 and b[28]==0 and len(b)==h+wr*len(v)+1,k
        assert (d/'keep.dbf').read_bytes()==b'keep'
        assert all(not (d/n).exists() for n in ['bad.dbf','bad2.dbf','bad3.dbf','bad4.dbf','bad5.dbf','overflow-total.dbf','shared.dbf'])
        assert (d/'source.dbf').read_bytes()==raw
        opts=['-DHR_DBF_ONLY','-DHR_DBF_SORTTOTAL','-I'+str(ROOT/'gui'),'--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')]
        probe('''FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   oTable:cFileName := "source.dbf"
   oTable:cAlias := "SRC"
   oTable:cRDD := "DBFNTX"
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTH"
   ? "OPEN", oTable:Open(), oOther:Open()
   SET DELETED ON
   dbSelectArea(2)
   ? "CLASS", oTable:SortTo("class-sort.dbf","KEY/D"), oTable:TotalTo("class-total.dbf","KEY","NUM,QTY"), Select()
   oTable:Close()
   ? "CLOSED", oTable:SortTo("x.dbf","KEY"), Select()
   oOther:Close()
RETURN NIL
''',['OPEN .T. .T.','CLASS .T. .T. 2','CLOSED .F. 2'],opts)
        assert records((d/'class-sort.dbf').read_bytes())==active_rows([ROWS[j] for j in [4,0,3,1,2,5]])
        assert records((d/'class-total.dbf').read_bytes())==active_rows(expected['natural.dbf'])
        for k,v in tables.items():assert (d/k).read_bytes()==v,k
        for command in ['SORT TO "x.dbf" ON KEY FOR .T.','TOTAL TO "x.dbf" ON KEY','TOTAL TO "x.dbf" ON KEY FIELDS NUM NEXT 2','SORT TO "x.dbf" ON KEY/Z','SORT TO "x.dbf" ON KEY,','SORT TO "x.dbf" ON KEY/A/D','SORT TO "x.dbf" ON KEY + "x"','? HrDbSortTo("x.dbf")']:
            prg.write_text('FUNCTION Main()\n '+command+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(prg),str(exe),*flags],cwd=d,capture_output=True,text=True,timeout=180)
            assert r.returncode!=0,(command,r.stdout,r.stderr)
        prg.write_text('FUNCTION Main()\n USE source\n SORT TO "keep.dbf" ON KEY\nRETURN NIL\n')
        run([hbc,str(prg),str(exe),*flags],d)
        r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=90)
        assert r.returncode!=0 and 'SORT TO rejected' in r.stderr,(r.returncode,r.stdout,r.stderr)
        assert (d/'keep.dbf').read_bytes()==b'keep'
        print('PASS V0059 SORT/TOTAL native command, class, stable order, exact sums, rejects, and physical files')
if __name__=='__main__':main()
