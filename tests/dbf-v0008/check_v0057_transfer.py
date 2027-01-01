"""V0057 native CSV/SDF transfer clauses, staged imports and cursor preservation."""
import argparse, os, pathlib, struct, subprocess, tempfile
from check_b16d_export import run,norm
from check_b08_b09_v0013 import fixture

def main():
    p=argparse.ArgumentParser(description=__doc__); p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    hbc=str(a.compiler.resolve())
    if a.mingw_bin:
        os.environ['PATH']=str(a.mingw_bin.resolve())+os.pathsep+os.environ.get('PATH','')
        os.environ['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    fields=[('KEY','C',1,0),('NUM','N',3,0),('LABEL','C',5,0)]
    raw=fixture(fields,[(x,str(i).encode().rjust(3),b'X'.ljust(5)) for i,x in enumerate([b'D',b'B',b'C',b'A'],1)])
    empty=fixture(fields,[])
    with tempfile.TemporaryDirectory(prefix='hr-v57-') as tmp:
        d=pathlib.Path(tmp);src=d/'source.dbf';dst=d/'dest.dbf';prg=d/'scope.prg';exe=d/('scope.exe' if os.name=='nt' else 'scope')
        src.write_bytes(raw);dst.write_bytes(empty);(d/'bad.csv').write_bytes(b'"A",2\n"B",9999\n')
        prg.write_text('''FUNCTION Main()
   LOCAL nLimit := 2
   dbUseArea(.T.,"DBFNTX","source.dbf","SRC",.F.,.F.)
   GO 2
   COPY TO "next.csv" FIELDS NUM,KEY NEXT nLimit FOR FieldGet(2) >= 2 DELIMITED
   ? "CURSOR", RecNo(), Bof(), Eof()
   COPY TO "rest.sdf" SDF FIELDS KEY,NUM REST
   COPY TO "while.csv" FIELDS KEY WHILE FieldGet(2) < 4 DELIMITED
   COPY TO "record.csv" DELIMITED FIELDS KEY RECORD 4
   COPY TO "zero.csv" FIELDS KEY NEXT 0 DELIMITED
   COPY TO "order.ntx" DELIMITED FIELDS KEY NEXT 1
RETURN NIL
''')
        # Last path intentionally invalid; no order or input file is touched.
        run([hbc,str(prg),str(exe),*flags],d)
        r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=45)
        assert r.returncode!=0 and 'scoped COPY TO rejected' in r.stderr,(r.returncode,r.stdout,r.stderr)
        assert norm(r.stdout)==['CURSOR 2 .F. .F.'],r.stdout
        assert (d/'next.csv').read_bytes()==b'2,"B"\r\n3,"C"\r\n'
        assert (d/'rest.sdf').read_bytes()==b'B  2\r\nC  3\r\nA  4\r\n'
        assert (d/'while.csv').read_bytes()==b'"B"\r\n"C"\r\n'
        assert (d/'record.csv').read_bytes()==b'"A"\r\n'
        assert (d/'zero.csv').read_bytes()==b''
        assert src.read_bytes()==raw and not (d/'order.ntx').exists()
        prg.write_text('''FUNCTION Main()
   dbUseArea(.T.,"DBFNTX","source.dbf","SRC",.F.,.F.)
   INDEX ON KEY TO "view.ntx"
   GO TOP
   COPY TO "index.csv" FIELDS KEY NEXT 2 DELIMITED
   ? "ORDER", RecNo()
   dbCloseAll()
   dbUseArea(.T.,"DBFNTX","dest.dbf","DEST",.F.,.F.)
   APPEND FROM "next.csv" FIELDS NUM,KEY FOR FieldGet(2) = 3 DELIMITED
   APPEND FROM "rest.sdf" FIELDS KEY,NUM RECORD 1 SDF
   APPEND FROM "rest.sdf" SDF FIELDS KEY,NUM WHILE FieldGet(2) < 4 NEXT 2
   ? "ROWS", RecCount(), RecNo()
   GO TOP
   DO WHILE !Eof()
      ? "ROW", FieldGet(1), FieldGet(2), Empty(FieldGet(3))
      SKIP
   ENDDO
   dbCloseAll()
RETURN NIL
''')
        run([hbc,str(prg),str(exe),*flags],d);got=run([str(exe)],d);print(got)
        assert norm(got)==['ORDER 4','ROWS 4 4','ROW C 3 .T.','ROW B 2 .T.','ROW B 2 .T.','ROW C 3 .T.'],got
        assert (d/'index.csv').read_bytes()==b'"A"\r\n"B"\r\n'
        before=dst.read_bytes()
        prg.write_text('''FUNCTION Main()
   dbUseArea(.T.,"DBFNTX","dest.dbf","DEST",.F.,.F.)
   APPEND FROM "bad.csv" FIELDS KEY,NUM NEXT 1 DELIMITED
RETURN NIL
''')
        run([hbc,str(prg),str(exe),*flags],d);r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=45)
        assert r.returncode!=0 and 'scoped APPEND FROM rejected' in r.stderr and dst.read_bytes()==before,r
        for bad in ['COPY TO "bad.csv" FIELDS KEY,KEY DELIMITED','COPY TO "bad.csv" NEXT 1 RECORD 1 DELIMITED','COPY TO "bad.csv" FOR 42 DELIMITED','APPEND FROM "source.dbf" FIELDS KEY','COPY TO "bad.csv" RECORD 1 WHILE .T. DELIMITED']:
            prg.write_text('FUNCTION Main()\n '+bad+'\nRETURN NIL\n')
            r=subprocess.run([hbc,str(prg),str(exe),*flags],cwd=d,capture_output=True,text=True,timeout=45);assert r.returncode!=0,(bad,r)
    print('PASS V0057 native text transfer clauses and staging')
if __name__=='__main__':main()
