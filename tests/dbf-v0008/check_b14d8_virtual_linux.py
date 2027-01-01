"""Real DBF/NTX virtual cell reader; no Windows GUI, no mock DBF."""
import argparse, struct, subprocess, tempfile, time
from pathlib import Path
from check_b14d4_datasource_paging import fixtures, ROOT, normalized

MAIN = """
FUNCTION Main()
   LOCAL nWork := 0, nCaller := 0, nLarge := 0, i := 0
   LOCAL c := HB_CStr("")
   dbUseArea(.T.,"DBFNTX","work.dbf","WORK",.F.,.F.)
   nWork := Select()
   dbGoTo(10240)
   dbUseArea(.T.,"DBFNTX","other.dbf","OTHER",.F.,.T.)
   nCaller := Select()
   dbSelectArea(Int(nWork))
   c := HrDbVirtualCell(nCaller,12344,0)
   ? "NATURAL",AllTrim(c),Select()==nCaller
   dbSelectArea(Int(nWork))
   ? "CURSOR",RecNo(),Bof(),Eof()
   dbGoBottom()
   dbSkip(1)
   c := HrDbVirtualCell(nCaller,0,0)
   dbSelectArea(Int(nWork))
   ? "EOF",AllTrim(c),RecNo(),Bof(),Eof()
   dbGoTop()
   dbSkip(-1)
   c := HrDbVirtualCell(nCaller,0,0)
   dbSelectArea(Int(nWork))
   ? "BOF",AllTrim(c),RecNo(),Bof(),Eof()
   dbCreateIndex("work.ntx","KEY")
   dbSetOrder(1)
   dbGoTop()
   c := HrDbVirtualCell(nCaller,10240,0)
   dbSelectArea(Int(nWork))
   ? "INDEX",AllTrim(c),RecNo()
   OrdScope(0,"010100")
   OrdScope(1,"010360")
   SET DELETED ON
   dbGoTop()
   c := HrDbVirtualCell(nCaller,256,0)
   dbSelectArea(Int(nWork))
   ? "SCOPED",AllTrim(c),RecNo()
   c := HrDbVirtualCell(nCaller,260,0)
   ? "INVALID",Len(c),Select()==nCaller
   dbSelectArea(Int(nWork))
   dbCloseArea()
   dbSelectArea(Int(nCaller))
   dbCloseArea()
   SET DELETED OFF
   dbUseArea(.T.,"DBFNTX","large.dbf","LARGE",.F.,.T.)
   nLarge := Select()
   dbGoTo(777777)
   FOR i := 1 TO 1000
      c := HrDbVirtualCell(nLarge,999999-i,0)
      IF c!="A00001"
         ? "FAIL"
         RETURN NIL
      ENDIF
   NEXT
   ? "LARGE",OrdKeyCount(),RecNo(),c
   dbCloseArea()
RETURN NIL
FUNCTION HrDbDisplay(v)
RETURN HB_CStr(v)
"""
EXPECTED="""
NATURAL 000001 .T.
CURSOR 10240 .F. .F.
EOF 012345 12346 .F. .T.
BOF 012345 1 .T. .F.
INDEX 010241 12345
SCOPED 010358 2246
INVALID 0 .T.
LARGE 1000000 777777 A00001
"""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=Path)
    a=p.parse_args()
    source=(ROOT/"gui/dbbrowse.prg").read_text()
    marker="#ifdef HR_DBF_DATASOURCE_VIRTUAL\n// Read only one requested cell"
    extracted=source[source.index(marker):]
    with tempfile.TemporaryDirectory(prefix="hr-b14d8-") as tmp:
        d=Path(tmp); orig=fixtures()
        head=bytearray(orig["empty.dbf"][:-1]);struct.pack_into("<I",head,4,1000000)
        orig["large.dbf"]=bytes(head)+b" A00001"*1000000+b"\x1a"
        for name,data in orig.items(): (d/name).write_bytes(data)
        (d/"main.prg").write_text(MAIN+"\n"+extracted)
        built=subprocess.run([str(a.compiler.resolve()),str(d/"main.prg"),str(d/"main"),"--target=linux","--external-as","-DHR_DBF_DATASOURCE_VIRTUAL"],cwd=d,capture_output=True,text=True,timeout=180)
        assert built.returncode==0,(built.stdout,built.stderr)
        start=time.perf_counter()
        r=subprocess.run([str(d/"main")],cwd=d,capture_output=True,text=True,timeout=60)
        elapsed=time.perf_counter()-start
        assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
        assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
        for name,data in orig.items(): assert (d/name).read_bytes()==data
        print(f"PASS B14D8 Linux DBF/NTX virtual cell reader (1,000 random-offset reads in 1M DBF; indexed/scoped mapping; cursor, area, original bytes; {elapsed:.3f}s incl index)")
if __name__=="__main__":main()
