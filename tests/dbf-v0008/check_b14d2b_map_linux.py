"""Run the production loader and map helpers against a real indexed DBF; mock GUI only."""
import argparse
from pathlib import Path
import subprocess
import tempfile
from check_b14d2b_datasource_views import fixtures, normalized, ROOT

MAIN = """
FUNCTION Main()
   LOCAL cMap := HB_CStr(""), nWork := 0, nCaller := 0
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   dbCreateIndex("work.ntx", "KEY")
   dbSetOrder(1)
   dbGoTo(3)
   nWork := Select()
   dbUseArea(.T., "DBFNTX", "other.dbf", "OTHER", .F., .T.)
   nCaller := Select()
   dbSelectArea(Int(nWork))
   cMap := HrDbBrowseMapBound(1, Int(nCaller))
   ? "AREA", Select()==nCaller
   dbSelectArea(Int(nWork))
   ? "CURSOR", RecNo()
   ? "LENGTH", Len(cMap)
   ? "ROW", HrDbBrowseMapRow(HB_CStr(cMap),2), HrDbBrowseMapRow(HB_CStr(cMap),3), HrDbBrowseMapRow(HB_CStr(cMap),1)
   ? "REC", HrDbBrowseMapRec(HB_CStr(cMap),0), HrDbBrowseMapRec(HB_CStr(cMap),1), HrDbBrowseMapRec(HB_CStr(cMap),2)
   ? "INVALID", HrDbBrowseMapRow(HB_CStr(cMap),4), HrDbBrowseMapRow(HB_CStr("|"),1), HrDbBrowseMapRec(HB_CStr(cMap),-1), HrDbBrowseMapRec(HB_CStr(cMap),3), HrDbBrowseMapRec(HB_CStr("|"),0)
   dbCloseArea()
RETURN NIL
FUNCTION MockError()
RETURN 0
FUNCTION MockCols(h)
RETURN 1
FUNCTION MockUpdate(h, l)
RETURN .T.
FUNCTION MockClear(h)
RETURN .T.
FUNCTION MockSet(h, row, col, value)
RETURN .T.
FUNCTION MockRefresh(h)
RETURN .T.
FUNCTION HrDbDisplay(v)
RETURN HB_CStr(v)
"""
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    args = parser.parse_args()
    text = (ROOT/"gui/dbbrowse.prg").read_text()
    start = text.index("#ifdef HR_DBF_DATASOURCE_VIEWS")
    end = text.index("FUNCTION HrDbBrowseSyncSelection",start)
    extracted = text[start:end] + "\n#endif\n"
    for old,new in [("HrGuiError()", "MockError()"),
                    ("UI_BrowseColCount(h)", "MockCols(Int(h))"),
                    ("HrGuiBrowseUpdate(h,", "MockUpdate(Int(h),"),
                    ("HrGuiBrowseClear(h)", "MockClear(Int(h))"),
                    ("UI_BrowseSetCell(h, row, col, v)", "MockSet(Int(h), Int(row), Int(col), HB_CStr(v))"),
                    ('UI_BrowseSetCell(h, row, col, "Si")', 'MockSet(Int(h), Int(row), Int(col), HB_CStr("Si"))'),
                    ('UI_BrowseSetCell(h, row, col, "No")', 'MockSet(Int(h), Int(row), Int(col), HB_CStr("No"))'),
                    ("UI_BrowseSetCell(h, row, col, HrDbDisplay(v))", "MockSet(Int(h), Int(row), Int(col), HB_CStr(HrDbDisplay(v)))"),
                    ("UI_BrowseRefresh(h)", "MockRefresh(Int(h))")]:
        extracted = extracted.replace(old,new)
    with tempfile.TemporaryDirectory(prefix="hr-b14d2b-map-") as tmp:
        d = Path(tmp)
        for name, raw in fixtures().items():
            (d/name).write_bytes(raw)
        (d/"map.prg").write_text(MAIN+"\n"+extracted)
        cmd = [str(args.compiler.resolve()), str(d/"map.prg"), str(d/"map"), "--target=linux","--external-as","-DHR_DBF_DATASOURCE_VIEWS"]
        built = subprocess.run(cmd, cwd=d, capture_output=True, text=True, timeout=180)
        assert built.returncode == 0, (built.stdout,built.stderr)
        ran = subprocess.run([str(d/"map")], cwd=d,capture_output=True,text=True,timeout=60)
        assert ran.returncode == 0 and not ran.stderr, (ran.returncode,ran.stdout,ran.stderr)
        assert normalized(ran.stdout) == normalized("AREA .T.\nCURSOR 3\nLENGTH 34\nROW 0 1 2\nREC 2 3 1\nINVALID -1 -1 0 0 0"), ran.stdout
    print("PASS B14D2B Linux physical record map (real indexed DBF, mock GUI loader, cursor/area, forward/reverse, empty and bounds)")
if __name__ == "__main__":
    main()
