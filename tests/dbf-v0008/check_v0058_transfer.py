"""V0058 real compiler/PRG: exclusive physical DBF transfer of memo snapshots
and append to maintained NTX/CDX. Source bytes and new-file protection."""
import argparse,os,pathlib,struct,tempfile
from check_b16d_export import run,norm
from check_b08_b09_v0013 import fixture
from check_v0053_import import records
P=pathlib.Path(__file__).resolve().parent
def memo_fixture(fpt):
    fields=[('KEY','C',2,0),('NOTE','M',4 if fpt else 10,0)]
    pointer=struct.pack('<I',8) if fpt else b'         1'
    empty=bytes(4) if fpt else b' '*10
    raw=bytearray(fixture(fields,[(b'A ',pointer),(b'B ',empty)]))
    raw[0]=0xf5 if fpt else 0x83
    value=b'alpha beta'
    aux=bytearray(512)
    if fpt:
        struct.pack_into('>IHH',aux,0,9,0,64);aux+=struct.pack('>II',1,len(value))+value
        aux+=bytes(576-len(aux))
    else:
        struct.pack_into('<I',aux,0,2);aux[5]=2;aux+=value+b'\x1a\x1a'
    return bytes(raw),bytes(aux)
def main():
    p=argparse.ArgumentParser();p.add_argument('--compiler',required=True,type=pathlib.Path);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    hbc=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','')
        os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    with tempfile.TemporaryDirectory(prefix='hr-v58-') as tmp:
        d=pathlib.Path(tmp);exe=d/('test.exe' if os.name=='nt' else 'test');prg=d/'test.prg'
        def probe(code,expect):
            prg.write_text(code,encoding='utf-8');run([hbc,str(prg),str(exe),*flags],d)
            got=run([str(exe)],d);print(got);assert norm(got)==expect,(got,expect)
        # Existing auxiliary or existing primary must never be overwritten;
        # if primary exists after auxiliary creation, rollback only that auxiliary.
        for stem,fpt,drv in [('dbt',False,'DBFNTX'),('fpt',True,'DBFCDX')]:
            raw,aux=memo_fixture(fpt);ext='fpt' if fpt else 'dbt'
            (d/(stem+'.dbf')).write_bytes(raw);(d/(stem+'.'+ext)).write_bytes(aux)
            (d/(stem+'occupied.'+ext)).write_bytes(b'protected memo')
            (d/(stem+'rollback.dbf')).write_bytes(b'protected primary')
            probe(f'''FUNCTION Main()
   dbUseArea(.T., "{drv}", "{stem}.dbf", "M", .F., .T.)
   dbGoTo(2)
   ? "SNAP", HrDbExportSnapshot("{stem}copy.dbf"), RecNo(), Select()
   ? "SCHEMA", HrDbCopyStructure("{stem}schema.dbf"), RecNo()
   ? "PROTECT", HrDbExportSnapshot("{stem}occupied.dbf"), HrDbExportSnapshot("{stem}rollback.dbf")
   dbCloseAll()
   dbUseArea(.T., "{drv}", "{stem}copy.dbf", "C", .F., .T.)
   GO TOP
   ? "REOPEN", FieldGet(1), FieldGet(2), RecCount()
   dbGoTo(2)
   ? "EMPTY", Empty(FieldGet(2))
   dbCloseAll()
RETURN NIL
''',['SNAP .T. 2 1','SCHEMA .T. 2','PROTECT .F. .F.','REOPEN A alpha beta 2','EMPTY .T.'])
            assert (d/(stem+'copy.dbf')).read_bytes()==raw
            assert (d/(stem+'copy.'+ext)).read_bytes()==aux
            assert (d/(stem+'schema.dbf')).read_bytes()[4:8]==bytes(4)
            assert len((d/(stem+'schema.'+ext)).read_bytes())==512
            assert (d/(stem+'.dbf')).read_bytes()==raw and (d/(stem+'.'+ext)).read_bytes()==aux
            assert (d/(stem+'occupied.'+ext)).read_bytes()==b'protected memo'
            assert not (d/(stem+'occupied.dbf')).exists() and not (d/(stem+'rollback.'+ext)).exists()
            assert (d/(stem+'rollback.dbf')).read_bytes()==b'protected primary'

            # Import a source's memo values into an independent snapshot.
            probe(f'''FUNCTION Main()
   dbUseArea(.T., "{drv}", "{stem}copy.dbf", "W", .F., .F.)
   ? "APPEND", HrDbAppendFrom("{stem}.dbf"), RecNo(), RecCount()
   dbGoTo(1)
   ? "OLD", FieldGet(2)
   dbGoTo(3)
   ? "NEW", FieldGet(2)
   dbGoTo(4)
   ? "EMPTY", Empty(FieldGet(2))
   dbCloseAll()
   dbUseArea(.T., "{drv}", "{stem}copy.dbf", "W", .F., .T.)
   dbGoTo(3)
   ? "REOPEN", FieldGet(2), RecCount(), RecNo()
   dbCloseAll()
RETURN NIL
''',['APPEND .T. 4 4','OLD alpha beta','NEW alpha beta','EMPTY .T.','REOPEN alpha beta 4 3'])
            added=(d/(stem+'copy.dbf')).read_bytes()
            assert records(added)[:2]==records(raw)
            expected=(struct.pack('<I',9) if fpt else b'         2')
            assert records(added)[2]==b' A '+expected
            assert (d/(stem+'.dbf')).read_bytes()==raw and (d/(stem+'.'+ext)).read_bytes()==aux
        fields=[('KEY','C',2,0),('NUM','N',6,0)]
        original=fixture(fields,[(b'B ',b'     2')])
        source=fixture(fields,[(b'A ',b'     1'),(b'C ',b'     3')])
        for name,x in [('src',source),('ntx',original),('cdx',original)]:(d/(name+'.dbf')).write_bytes(x)
        probe('''FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "ntx.dbf", "N", .F., .F.)
   INDEX ON KEY TO "ntx.ntx"
   ? "NTX", HrDbAppendFrom("src.dbf"), RecCount(), RecNo(), Select()
   ? "SEEK", dbSeek("A"), RecNo(), FieldGet(2)
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "cdx.dbf", "C", .F., .F.)
   INDEX ON KEY TAG ALPHA
   ? "CDX", HrDbAppendFrom("src.dbf"), RecCount(), RecNo()
   ? "SEEK", dbSeek("C"), RecNo(), FieldGet(2)
   dbCloseAll()
RETURN NIL
''',['NTX .T. 3 3 1','SEEK .T. 2 1','CDX .T. 3 3','SEEK .T. 3 3'])
        probe('''FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "ntx.dbf", "N", .F., .T.)
   dbSetIndex("ntx.ntx")
   ? "NTX", dbSeek("C"), RecNo(), FieldGet(2)
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "cdx.dbf", "C", .F., .T.)
   OrdSetFocus("ALPHA")
   ? "CDX", dbSeek("A"), RecNo(), FieldGet(2)
   dbCloseAll()
RETURN NIL
''',['NTX .T. 3 3','CDX .T. 2 1'])
        for name in ('ntx','cdx'):
            assert records((d/(name+'.dbf')).read_bytes())==records(original)+records(source)
        assert (d/'src.dbf').read_bytes()==source
    print('PASS V0058 memo physical snapshots, exclusive creations and indexed physical append')
if __name__=='__main__':main()
