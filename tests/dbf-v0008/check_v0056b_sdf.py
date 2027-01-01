"""V0056B: staged SDF/TXT import, exact DBF bytes, malformed input, class."""
import argparse,os,pathlib,struct,subprocess,tempfile
from check_b16d_export import run,norm
from check_b08_b09_v0013 import fixture
from check_v0053_import import records
from check_v0056a_sdf import FIELDS,RECORDS,EXPECTED,source
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
CANON=[RECORDS[0],RECORDS[1],(b'B',RECORDS[2][1],b'0.00'.rjust(9),b'0.50'.rjust(7),RECORDS[2][4],b'F'),
       (b'D',RECORDS[3][1],b'2.00'.rjust(9),RECORDS[3][3],RECORDS[3][4],b'T')]
def bytes_table(rows):
    b=bytearray(fixture(FIELDS,rows));b[29]=3;return bytes(b)
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    hbc=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','');os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    original=bytearray(bytes_table([CANON[1]]));original[struct.unpack_from('<H',original,8)[0]]=ord('*');original=bytes(original)
    empty=bytes_table([])
    csvdata=b''.join(EXPECTED)
    # Prefix a valid complete row to malformed later rows: no partial import.
    row=EXPECTED[0][:-2]
    def replace_field(start,width,value):
        assert len(value)==width
        return row[:start]+value+row[start+width:]+b'\r\n'
    invalid={
        'few.sdf':row[:-1]+b'\n',
        'many.sdf':row+b'X\n',
        'missingnewline.sdf':row+row+b'\n',
        'blankline.sdf':b'\n',
        'overflow.sdf':replace_field(13,9,b'999999999'),
        'decimal.sdf':replace_field(13,9,b'1.001'.rjust(9)),
        'numeric.sdf':replace_field(13,9,b'1e2'.rjust(9)),
        'date.sdf':replace_field(29,8,b'20260229'),
        'zero.sdf':replace_field(29,8,b'00000000'),
        'logical.sdf':replace_field(37,1,b'X'),
        'control.sdf':replace_field(1,12,b'a\0b'.ljust(12)),
        'sub.sdf':replace_field(1,12,b'a\x1ab'.ljust(12)),
        'newline.sdf':replace_field(1,12,b'a\nb'.ljust(12)),
        'barecr.sdf':row+b'\r',
    }
    mixed_input=(b'C'+b'unquoted'.ljust(12)+b'+1'.rjust(9)+b'.5'.rjust(7)+b'20240229'+b't\n'
                 +b'D'+b' '*12+b' '*9+b' '*7+b' '*8+b'?'+b'\x1a')
    with tempfile.TemporaryDirectory(prefix='hr-v56b-') as tmp:
        d=pathlib.Path(tmp);exe=d/('test.exe' if os.name=='nt' else 'test');prg=d/'probe.prg'
        tables={k:original for k in ('dest.dbf','protected.dbf','other.dbf','indexed.dbf','sibling.dbf','relation.dbf')}
        tables.update({k:empty for k in ('command.dbf','class.dbf','large.dbf','round.dbf')})
        tables['source.dbf']=source()
        tables['sibling.ntx']=b'not an index'
        memo=bytearray(fixture([('NOTE','M',10,0)],[(b' '*10,)]));memo[0]=0x83
        tables['memo.dbf']=bytes(memo);tables['memo.dbt']=bytes([1,0,0,0,0,2])+bytes(506)
        for k,v in tables.items():(d/k).write_bytes(v)
        texts={'data.sdf':csvdata,'bare.txt':EXPECTED[0], 'empty.sdf':b'','dos.sdf':b'\x1a','bom.sdf':b'\xef\xbb\xbf'+csvdata,
               'mixed.sdf':mixed_input,
               'large.sdf':EXPECTED[0]*600}
        texts.update({k:EXPECTED[0]+v for k,v in invalid.items()})
        for k,v in texts.items():(d/k).write_bytes(v)
        (d/'dir.sdf').mkdir()
        if os.name!='nt':os.mkfifo(d/'fifo.sdf')
        def probe(code,expected,opts=()):
            prg.write_text(code,encoding='utf-8')
            run([hbc,str(prg),str(exe),*flags,*opts],d)
            got=run([str(exe)],d);print(got)
            assert norm(got)==expected,(norm(got),expected)
        bad_names=list(invalid)+['bom.sdf','missing.sdf','source.dbf','dir.sdf']
        if os.name!='nt':bad_names+=['fifo.sdf']
        rejects='\n'.join(f'   ? "{k}", HrDbImportSdf("{k}"), RecNo(), RecCount()' for k in bad_names)
        probe('''FUNCTION Main()
   LOCAL cFile := "data"
   ? "NONE", HrDbImportSdf("data.sdf")
   dbUseArea(.T.,"DBFNTX","dest.dbf","DEST",.F.,.F.)
   dbUseArea(.T.,"DBFNTX","other.dbf","OTHER",.F.,.T.)
   dbSelectArea(1)
   dbGoTo(1)
'''+rejects+'''
   ? "EMPTY", HrDbImportSdf("empty.sdf"), HrDbImportSdf("dos.sdf"), RecNo(), RecCount()
   SET DELETED ON
   ? "IMPORT", HrDbImportSdf(cFile), RecCount(), RecNo(), Select(), Deleted()
   dbGoTo(2)
   ? "FIRST", FieldGet(1), FieldGet(3), DtoS(FieldGet(5)), FieldGet(6)
   dbGoTo(3)
   ? "BLANKDATE", Empty(FieldGet(5)), Deleted()
   dbCommit()
   dbCloseAll()
   dbUseArea(.T.,"DBFCDX","command.dbf","CMD",.F.,.F.)
   APPEND FROM (cFile + ".sdf") SDF
   APPEND FROM bare SDF
   APPEND FROM "mixed.sdf" SDF
   ? "COMMAND", RecCount(), RecNo()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","large.dbf","BIG",.F.,.F.)
   ? "GROWTH", HrDbImportSdf("large.sdf"), RecCount(), RecNo()
   dbCloseAll()
RETURN NIL
''',['NONE .F.']+[k+' .F. 1 1' for k in bad_names]+[
'EMPTY .T. .T. 1 1','IMPORT .T. 5 5 1 .F.','FIRST C -12.30 20260103 .T.','BLANKDATE .T. .F.','COMMAND 7 7','GROWTH .T. 600 600'])
        # Separate executable for guard tests and physical re-open.
        probe('''FUNCTION Main()
   dbUseArea(.T.,"DBFNTX","protected.dbf","P",.F.,.T.)
   ? "RO", HrDbImportSdf("data.sdf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","protected.dbf","P",.T.,.F.)
   ? "SHARED", HrDbImportSdf("data.sdf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","indexed.dbf","I",.F.,.F.)
   INDEX ON KEY TO "index.ntx"
   ? "INDEX", HrDbImportSdf("data.sdf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","sibling.dbf","S",.F.,.F.)
   ? "SIBLING", HrDbImportSdf("data.sdf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","protected.dbf","P",.F.,.F.)
   SET FILTER TO NUM >= 0
   ? "FILTER", HrDbImportSdf("data.sdf"), RecCount()
   dbClearFilter()
   dbUseArea(.T.,"DBFNTX","relation.dbf","CHILD",.F.,.F.)
   INDEX ON KEY TO "rel.ntx"
   dbSelectArea(1)
   SET RELATION TO KEY INTO CHILD
   ? "RELATION", HrDbImportSdf("data.sdf"), RecCount(), Select()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","memo.dbf","MEMO",.F.,.F.)
   ? "MEMO", HrDbImportSdf("data.sdf"), RecCount()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","dest.dbf","D",.F.,.T.)
   SET DELETED OFF
   dbGoTo(1)
   ? "REOPEN", RecCount(), Deleted()
   dbGoTo(5)
   ? "LAST", FieldGet(1), FieldGet(3), FieldGet(6)
   dbCloseAll()
RETURN NIL
''',['RO .F. 1','SHARED .F. 1','INDEX .F. 1','SIBLING .F. 1','FILTER .F. 1','RELATION .F. 1 1','MEMO .F. 1','REOPEN 5 .T.','LAST D 2.00 .T.'])
        # Direct round trip using the existing V0056A export runtime.
        probe('''FUNCTION Main()
   dbUseArea(.T.,"DBFNTX","source.dbf","SRC",.F.,.T.)
   SET DELETED OFF
   COPY TO "round.sdf" SDF
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","round.dbf","R",.F.,.F.)
   APPEND FROM "round.sdf" SDF
   ? "ROUND", RecCount(), RecNo()
   dbCloseAll()
RETURN NIL
''',['ROUND 4 4'])
        assert (d/'round.sdf').read_bytes()==csvdata
        opts=['-DHR_DBF_ONLY','-DHR_DBF_SDF','-I'+str(ROOT/'gui'),'--with='+str(ROOT/'gui/adoconnection.prg'),'--with='+str(ROOT/'gui/dbftable.prg')]
        probe('''FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   oTable:cFileName := "class.dbf"
   oTable:cAlias := "CL"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   ? "OPEN", oTable:Open(), oOther:Open()
   dbSelectArea(2)
   ? "CLASS", oTable:ImportSdf("data.sdf"), Select(), oTable:RecNo()
   ? "FAIL", oTable:ImportSdf("few.sdf"), Select(), oTable:RecCount()
   oTable:Close()
   ? "CLOSED", oTable:ImportSdf("data.sdf"), Select()
   oOther:Close()
RETURN NIL
''',['OPEN .T. .T.','CLASS .T. 2 4','FAIL .F. 2 4','CLOSED .F. 2'],opts)
        newrows=records(bytes_table(CANON))
        mixed=records(bytes_table([(b'C',b'unquoted'.ljust(12),b'1.00'.rjust(9),b'0.50'.rjust(7),b'20240229',b'T'),(b'D',b' '*12,b'0.00'.rjust(9),b'0.00'.rjust(7),b' '*8,b'F')]))
        for name,expected in [('dest.dbf',records(original)+newrows),('command.dbf',newrows+[newrows[0]]+mixed),('large.dbf',[newrows[0]]*600),('round.dbf',newrows),('class.dbf',newrows)]:
            raw=(d/name).read_bytes();assert records(raw)==expected and raw[-1]==26,(name,records(raw),expected)
            _,h,w=struct.unpack_from('<IHH',raw,4)
            assert raw[8:h]==tables[name][8:h] and len(raw)==h+w*len(expected)+1,name
        for k,v in tables.items():
            if k not in ('dest.dbf','command.dbf','large.dbf','round.dbf','class.dbf'):
                assert (d/k).read_bytes()==v,k
        assert all((d/k).read_bytes()==v for k,v in texts.items())
        for call in ('HrDbImportSdf()','HrDbImportSdf(1)','HrDbImportSdf("x.sdf",.T.)','APPEND FROM "x.sdf" SDF WITH TAB','APPEND FROM "x.sdf" FOR .T. FOR .F. SDF','APPEND FROM "x.txt" SDF FOR .T. FOR .F.'):
            prg.write_text('FUNCTION Main()\n '+call+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(prg),str(exe),*flags],cwd=d,capture_output=True,text=True,timeout=45)
            assert r.returncode!=0,(call,r.stdout,r.stderr)
        prg.write_text('FUNCTION Main()\n dbUseArea(.T.,"DBFNTX","protected.dbf","P",.F.,.F.)\n APPEND FROM "few.sdf" SDF\nRETURN NIL\n')
        run([hbc,str(prg),str(exe),*flags],d)
        r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=45)
        assert r.returncode!=0 and 'APPEND FROM SDF rejected' in r.stderr,(r.stdout,r.stderr)
        assert (d/'protected.dbf').read_bytes()==original
    print('PASS V0056B native SDF import, validation before write, roundtrip, class and byte integrity')
if __name__=='__main__':main()
