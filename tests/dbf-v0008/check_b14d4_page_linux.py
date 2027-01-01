"""Production PRG page loader, real Linux DBF/NTX, mock GUI calls only."""
import argparse, struct, subprocess, tempfile, time
from pathlib import Path
from check_b14d4_datasource_paging import fixtures, COUNT, normalized, ROOT

MAIN = """
STATIC nCells := 0
STATIC nMaxRow := -1
FUNCTION Main()
   LOCAL cMap := HB_CStr(""), nWork := 0, nCaller := 0, nLarge := 0, i := 0
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   SET DELETED OFF
   dbGoTo(10240)
   nWork := Select()
   dbUseArea(.T., "DBFNTX", "other.dbf", "OTHER", .F., .T.)
   nCaller := Select()
   dbSelectArea(Int(nWork))
   cMap := HrDbBrowsePageBound(1, Int(nCaller), 10241, 128)
   ? "AREA", Select()==nCaller
   dbSelectArea(Int(nWork))
   ? "CURSOR", RecNo(), Bof(), Eof()
   ? "NATURAL", HrDbBrowseMapRec(HB_CStr(cMap),0), HrDbBrowseMapRec(HB_CStr(cMap),127), nCells, nMaxRow
   cMap := HrDbBrowsePageBound(1, Int(nCaller), 12289, 57)
   ? "TAIL", HrDbBrowseMapRec(HB_CStr(cMap),0), HrDbBrowseMapRec(HB_CStr(cMap),56), HrDbBrowseMapRec(HB_CStr(cMap),57), nCells
   dbSelectArea(Int(nWork))
   dbGoBottom()
   dbSkip(1)
   cMap := HrDbBrowsePageBound(1, Int(nCaller), 12289, 57)
   dbSelectArea(Int(nWork))
   ? "EOF", Bof(), Eof(), RecNo()
   dbGoTop()
   dbSkip(-1)
   cMap := HrDbBrowsePageBound(1, Int(nCaller), 1, 128)
   dbSelectArea(Int(nWork))
   ? "BOF", Bof(), Eof(), RecNo()
   // Repeated distant pages should never grow the rendered row bound.
   FOR i := 1 TO 50
      dbSelectArea(Int(nWork))
      cMap := HrDbBrowsePageBound(1, Int(nCaller), 10241, 128)
      IF Len(cMap) != 1409 .OR. nCells != 128
         ? "FAIL"
         RETURN NIL
      ENDIF
   NEXT
   ? "REPEAT", nCells, nMaxRow
   dbSelectArea(Int(nWork))
   dbCreateIndex("work.ntx", "KEY")
   dbSetOrder(1)
   dbGoTop()
   cMap := HrDbBrowsePageBound(1, Int(nCaller), 10241, 128)
   dbSelectArea(Int(nWork))
   ? "INDEX", RecNo(), HrDbBrowseMapRec(HB_CStr(cMap),0), HrDbBrowseMapRec(HB_CStr(cMap),127), nCells
   OrdScope(0, "010100")
   OrdScope(1, "010360")
   SET DELETED ON
   dbGoTop()
   ? "VISIBLE", OrdKeyCount(), OrdKeyNo()
   cMap := HrDbBrowsePageBound(1, Int(nCaller), 257, 3)
   ? "SCOPETAIL", HrDbBrowseMapRec(HB_CStr(cMap),0), HrDbBrowseMapRec(HB_CStr(cMap),2), nCells, Select()==nCaller
   dbSelectArea(Int(nWork))
   ? "RESTORE", RecNo(), OrdKeyNo()
   cMap := HrDbBrowsePageBound(1, Int(nCaller), 260, 1)
   ? "INVALID", Len(cMap), Select()==nCaller
   dbSelectArea(Int(nWork))
   OrdScope(0,"999999")
   OrdScope(1,"999999")
   dbGoTop()
   ? "EMPTYCOUNT", OrdKeyCount()
   cMap := HrDbBrowsePageBound(1, Int(nCaller), 1, 0)
   ? "EMPTY", Len(cMap), nCells, Select()==nCaller
   dbSelectArea(Int(nWork))
   dbCloseArea()
   dbSelectArea(Int(nCaller))
   dbCloseArea()
   // Natural-order million-row stress: 100 distant page fills.
   SET DELETED OFF
   dbUseArea(.T., "DBFNTX", "large.dbf", "LARGE", .F., .T.)
   nLarge := Select()
   dbGoTo(777777)
   FOR i := 1 TO 100
      cMap := HrDbBrowsePageBound(1, Int(nLarge), 999873, 128)
      IF Len(cMap) != 1409 .OR. nCells != 128
         ? "LARGEFAIL"
         RETURN NIL
      ENDIF
   NEXT
   ? "LARGE", OrdKeyCount(), RecNo(), HrDbBrowseMapRec(HB_CStr(cMap),0), HrDbBrowseMapRec(HB_CStr(cMap),127), nCells, nMaxRow
   dbCloseArea()
RETURN NIL
FUNCTION MockError()
RETURN 0
FUNCTION MockCols(h)
RETURN 1
FUNCTION MockUpdate(h, l)
RETURN .T.
FUNCTION MockClear(h)
   nCells := 0
   nMaxRow := -1
RETURN .T.
FUNCTION MockSet(h, row, col, value)
   nCells := nCells + 1
   IF row > nMaxRow
      nMaxRow := row
   ENDIF
RETURN .T.
FUNCTION MockRefresh(h)
RETURN .T.
FUNCTION HrDbDisplay(v)
RETURN HB_CStr(v)
"""
EXPECTED = """
AREA .T.
CURSOR 10240 .F. .F.
NATURAL 10241 10368 128 127
TAIL 12289 12345 0 57
EOF .F. .T. 12346
BOF .T. .F. 1
REPEAT 128 127
INDEX 12345 2105 1978 128
VISIBLE 259 1
SCOPETAIL 1988 1986 3 .T.
RESTORE 2246 1
INVALID 0 .T.
EMPTYCOUNT 0
EMPTY 1 0 .T.
LARGE 1000000 777777 999873 1000000 128 127
"""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    args=p.parse_args()
    source=(ROOT/"gui/dbbrowse.prg").read_text()
    start=source.index("#ifdef HR_DBF_DATASOURCE_VIEWS")
    end=source.index("FUNCTION HrDbBrowseSyncSelection",start)
    extracted=source[start:end]+"\n#endif\n"
    for old,new in [("HrGuiError()", "MockError()"),
                    ("UI_BrowseColCount(h)", "MockCols(Int(h))"),
                    ("HrGuiBrowseUpdate(h,", "MockUpdate(Int(h),"),
                    ("HrGuiBrowseClear(h)", "MockClear(Int(h))"),
                    ("UI_BrowseSetCell(h, row, col, v)", "MockSet(Int(h), Int(row), Int(col), HB_CStr(v))"),
                    ('UI_BrowseSetCell(h, row, col, "Si")', 'MockSet(Int(h), Int(row), Int(col), HB_CStr("Si"))'),
                    ('UI_BrowseSetCell(h, row, col, "No")', 'MockSet(Int(h), Int(row), Int(col), HB_CStr("No"))'),
                    ("UI_BrowseSetCell(h, row, col, HrDbDisplay(v))", "MockSet(Int(h), Int(row), Int(col), HB_CStr(HrDbDisplay(v)))"),
                    ("UI_BrowseRefresh(h)", "MockRefresh(Int(h))")]:
        extracted=extracted.replace(old,new)
    with tempfile.TemporaryDirectory(prefix="hr-b14d4-page-linux-") as tmp:
        d=Path(tmp)
        original=fixtures()
        header=bytearray(original["empty.dbf"][:-1])
        struct.pack_into("<I",header,4,1_000_000)
        original["large.dbf"]=bytes(header)+b" A00001"*1_000_000+b"\x1a"
        for name,raw in original.items():
            (d/name).write_bytes(raw)
        (d/"page.prg").write_text(MAIN+"\n"+extracted)
        cmd=[str(args.compiler.resolve()),str(d/"page.prg"),str(d/"page"),"--target=linux","--external-as","-DHR_DBF_DATASOURCE_VIEWS","-DHR_DBF_DATASOURCE_PAGING"]
        built=subprocess.run(cmd,cwd=d,capture_output=True,text=True,timeout=180)
        assert built.returncode==0,(built.stdout,built.stderr)
        start=time.perf_counter()
        ran=subprocess.run([str(d/"page")],cwd=d,capture_output=True,text=True,timeout=120)
        elapsed=time.perf_counter()-start
        assert ran.returncode==0 and not ran.stderr,(ran.returncode,ran.stdout,ran.stderr)
        assert normalized(ran.stdout)==normalized(EXPECTED),(ran.stdout,EXPECTED)
        for name,raw in original.items():
            assert (d/name).read_bytes()==raw,name
        print(f"PASS B14D4 Linux real DBF/NTX ({COUNT} records; 50 repeated indexed-table pages + 100 pages near tail of 1,000,000-record natural-order DBF; max 128 cells and 1409 map bytes/page; {elapsed:.3f} s total incl index construction; mock GUI)")
if __name__=="__main__":
    main()
