"""V0053: DBF import, safety rejections, real PRG and byte verification."""
import argparse, os, pathlib, struct, subprocess, tempfile
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
FIELDS=[('KEY','C',2,0),('NUM','N',8,2),('DAY','D',8,0),('ACTIVE','L',1,0)]
ROWS=[(b'A ',b'   -3.25',b'20260103',b'T'),(b'B ',b'   10.50',b'20260101',b'F'),(b'C ',b'    0.00',b'        ',b'?')]
def records(raw):
    count,header,width=struct.unpack_from('<IHH',raw,4)
    return [raw[header+i*width:header+(i+1)*width] for i in range(count)]
def norm(s):return [' '.join(t.split()) for t in s.splitlines() if t.strip()]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args(); compiler=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','')
        os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    target='windows' if os.name=='nt' else 'linux'
    flags=['--target='+target]+(['--external-as'] if target=='linux' else [])
    source=bytearray(fixture(FIELDS,ROWS));_,h,w=struct.unpack_from('<IHH',source,4);source[h+w]=ord('*')
    original=fixture(FIELDS,[ROWS[2]]);empty=fixture(FIELDS,[])
    wrong=fixture([('BAD','C',2,0),*FIELDS[1:]],ROWS)
    cp=bytearray(source);cp[29]=3
    malformed=bytearray(source);malformed[h]=ord('!')
    all_deleted=bytearray(source)
    for b in range(3):all_deleted[h+b*w]=ord('*')
    memo=bytearray(fixture([('NOTE','M',10,0)],[(b' '*10,)]));memo[0]=0x83
    memo_aux=bytes([1,0,0,0,0,2])+bytes(506)
    with tempfile.TemporaryDirectory(prefix='hr-v53-import-') as tmp:
        d=pathlib.Path(tmp)
        fixtures={'source.dbf':source,'dest.dbf':original,'active.dbf':empty,
                  'other.dbf':original,'empty.dbf':empty,'wrong.dbf':wrong,
                  'codepage.dbf':cp,'corrupt.dbf':malformed,'protected.dbf':original,
                  'indexed.dbf':original,'sibling.dbf':original,'sibling.ntx':b'not an index',
                  'command.dbf':empty,'class.dbf':empty,'locked.dbf':source,'relation.dbf':source,'deleted.dbf':all_deleted,'memo.dbf':memo,'memo.dbt':memo_aux}
        for name,raw in fixtures.items():(d/name).write_bytes(raw)
        seq=0
        def run(code,expected=None,opts=(),fail=False):
            nonlocal seq
            seq+=1;prg=d/f'probe{seq}.prg';exe=d/(f'probe{seq}.exe' if os.name=='nt' else f'probe{seq}')
            prg.write_text(code,encoding='utf-8')
            r=subprocess.run([compiler,str(prg),str(exe),*flags,*opts],cwd=d,capture_output=True,text=True,timeout=180)
            assert r.returncode==0,(r.stdout,r.stderr,code)
            r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=90)
            print(r.stdout,end='')
            if fail:
                assert r.returncode!=0 and 'APPEND FROM rejected' in r.stderr,(r.stdout,r.stderr)
            else:
                assert r.returncode==0 and not r.stderr,(r.stdout,r.stderr)
                assert norm(r.stdout)==expected,(norm(r.stdout),expected)
        run('''FUNCTION Main()
   LOCAL cFile := "source"
   ? "NONE", HrDbAppendFrom(cFile)
   dbUseArea(.T.,"DBFNTX","dest.dbf","DEST",.F.,.F.)
   dbUseArea(.T.,"DBFNTX","other.dbf","OTHER",.F.,.T.)
   dbSelectArea(1)
   dbGoTo(1)
   ? "REJECT", HrDbAppendFrom("missing.dbf"), HrDbAppendFrom("wrong.dbf"), HrDbAppendFrom("codepage.dbf"), HrDbAppendFrom("corrupt.dbf"), HrDbAppendFrom("dest.dbf"), HrDbAppendFrom("source.csv"), RecNo(), RecCount()
   SET DELETED OFF
   ? "IMPORT", HrDbAppendFrom(cFile + ".dbf"), RecCount(), RecNo(), Select()
   dbGoTo(3)
   ? "DELETED", Deleted(), FieldGet(1), FieldGet(2)
   ? "EMPTY", HrDbAppendFrom("empty.dbf"), RecNo(), RecCount()
   dbCommit()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","active.dbf","ACT",.F.,.F.)
   SET DELETED ON
   APPEND FROM (cFile)
   ? "ACTIVE", RecCount(), RecNo(), FieldGet(1)
   ? "ALLDELETED", HrDbAppendFrom("deleted.dbf"), RecNo(), RecCount()
   ? "MEMO", HrDbAppendFrom("memo.dbf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","protected.dbf","PROT",.F.,.T.)
   ? "RO", HrDbAppendFrom("source.dbf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","protected.dbf","PROT",.T.,.F.)
   ? "SHARED", HrDbAppendFrom("source.dbf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","indexed.dbf","IDX",.F.,.F.)
   INDEX ON KEY TO "index.ntx"
   ? "INDEX", HrDbAppendFrom("source.dbf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","sibling.dbf","SIB",.F.,.F.)
   ? "SIBLING", HrDbAppendFrom("source.dbf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","command.dbf","CMD",.F.,.F.)
   SET DELETED OFF
   APPEND FROM "source.dbf"
   APPEND FROM source
   ? "COMMAND", RecCount(), RecNo()
   dbCloseAll()
RETURN NIL
''',['NONE .F.','REJECT .F. .F. .F. .F. .F. .F. 1 1','IMPORT .T. 4 4 1','DELETED .T. B 10.50','EMPTY .T. 3 4','ACTIVE 2 2 C','ALLDELETED .T. 2 2','MEMO .F. 2','RO .F. 1','SHARED .F. 1','INDEX .T. 3','SIBLING .F. 1','COMMAND 6 6'])
        run('''FUNCTION Main()
   LOCAL oWork := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   oWork:cFileName := "class.dbf"
   oWork:cAlias := "WORK"
   oWork:cRDD := "DBFNTX"
   oWork:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oWork:Open(), oOther:Open()
   dbSelectArea(2)
   ? "CLASS", oWork:AppendFrom("source.dbf"), Select(), oWork:RecNo()
   ? "FAIL", oWork:AppendFrom("wrong.dbf"), Select(), oWork:RecNo()
   oWork:Close()
   oOther:Close()
RETURN NIL
''',['OPEN .T. .T.','CLASS .T. 2 3','FAIL .F. 2 3'],['-DHR_DBF_ONLY','-DHR_DBF_IMPORT','-I'+str(ROOT/'gui'),'--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')])
        run('''FUNCTION Main()
   dbUseArea(.T.,"DBFNTX","protected.dbf","P",.F.,.F.)
   APPEND FROM "wrong.dbf"
RETURN NIL
''',fail=True)
        # Source already open, same file with another spelling, and active
        # filter/relations are all guard cases, never partial writes.
        run('''FUNCTION Main()
   dbUseArea(.T.,"DBFNTX","protected.dbf","P",.F.,.F.)
   dbUseArea(.T.,"DBFNTX","locked.dbf","S",.F.,.T.)
   dbSelectArea(1)
   ? "LOCKED", HrDbAppendFrom("locked.dbf"), HrDbAppendFrom("./protected.dbf")
   dbSetFilter("NUM >= 0")
   ? "FILTER", HrDbAppendFrom("source.dbf")
   dbClearFilter()
   dbUseArea(.T.,"DBFNTX","relation.dbf","CHILD",.F.,.F.)
   INDEX ON KEY TO "rel.ntx"
   dbSelectArea(1)
   dbSetRelation("CHILD","KEY")
   ? "RELATION", HrDbAppendFrom("source.dbf"), RecCount(), Select()
   dbCloseAll()
RETURN NIL
''',['LOCKED .F. .F.','FILTER .F.','RELATION .F. 1 1'])
        rows=records(source)
        for f,expected in [('dest.dbf',records(original)+rows),('active.dbf',[rows[0],rows[2]]),('command.dbf',rows*2),('class.dbf',rows)]:
            raw=(d/f).read_bytes()
            assert records(raw)==expected and raw[-1]==26
            assert raw[8:h]==original[8:h],f
            assert len(raw)==h+len(expected)*w+1
        for f in ('source.dbf','other.dbf','empty.dbf','wrong.dbf','codepage.dbf','corrupt.dbf','protected.dbf','sibling.dbf','sibling.ntx','locked.dbf','deleted.dbf','memo.dbf','memo.dbt'):
            assert (d/f).read_bytes()==fixtures[f],f
        assert records((d/'indexed.dbf').read_bytes())==records(original)+[rows[0],rows[2]]
        # Separate process opening the persisted result proves the reader
        # accepts it, including deletion and numeric/date/logical payloads.
        run('''FUNCTION Main()
   dbUseArea(.T.,"DBFNTX","dest.dbf","D",.F.,.T.)
   dbGoTo(2)
   ? "REOPEN", RecCount(), RecNo(), FieldGet(1), FieldGet(2)
   dbGoTo(3)
   ? "ROW3", Deleted(), FieldGet(1), FieldGet(2)
   dbCloseAll()
RETURN NIL
''',['REOPEN 4 2 A -3.25','ROW3 .T. B 10.50'])
        for call in ('HrDbAppendFrom()', 'HrDbAppendFrom(42)', 'HrDbAppendFrom("x",.T.)','APPEND FROM "x" FOR .T.'):
            seq+=1;bad=d/f'bad{seq}.prg';bad.write_text('FUNCTION Main()\n   '+call+'\nRETURN NIL\n')
            r=subprocess.run([compiler,str(bad),str(d/f'bad{seq}.s'),*flags],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
    print('PASS V0053 DBF APPEND FROM, class, physical bytes, refusal and reopen')
if __name__=='__main__':main()
