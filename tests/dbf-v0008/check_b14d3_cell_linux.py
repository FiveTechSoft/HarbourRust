"""Real DBF + production cell-write methods, mock visible GUI only on Linux."""
import argparse
from pathlib import Path
import re
import subprocess
import tempfile
from check_b14d3_cell_edit import fixtures, normalized, ROOT

MAIN = """
#include "hbclass.ch"
STATIC nShown := 0
FUNCTION MockGuiError()
RETURN 0
FUNCTION MockRowCount(h)
RETURN 3
FUNCTION MockSelected(h)
RETURN 2
FUNCTION MockColCount(h)
RETURN 4
FUNCTION MockGetCell(h, row, col)
   IF col == 2
      RETURN "Si"
   ENDIF
   IF nShown == 0
      RETURN "OLD "
   ENDIF
RETURN "EDIT"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource, nCaller
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   nCaller := Select()
   oTable:GoTo(1)
   oSource := TDataSource():New(oTable)
   ? "BADROW", oSource:WriteViewCell(10,0,1,"NO")
   ? "NUMERIC", oSource:WriteViewCell(10,2,3,"99")
   ? "WIDTH", oSource:WriteViewCell(10,2,1,"LONGER")
   ? "WRONG_TYPE", oSource:WriteViewCell(10,2,1,.T.)
   ? "CANCEL", oSource:BeginCellEdit(10,2,1), oSource:CancelCellEdit(), oSource:CommitCellEdit("NO")
   oSource:lDirty := .T.
   ? "DIRTY", oSource:WriteViewCell(10,2,1,"NO"), AllTrim(HB_CStr(oSource:FieldGet(2)))
   oSource:lDirty := .F.
   ? "WRITE", oSource:WriteViewCell(10,2,1,"EDIT"), AllTrim(HB_CStr(oSource:FieldGet(2))), Select()==nCaller
   nShown := 1
   ? "LOGIC", oSource:WriteViewCell(10,2,2,.F.), oSource:FieldGet(3)
   ? "BEGIN", oSource:BeginCellEdit(10,2,1)
   oTable:FieldPut(2,"EXT")
   ? "STALE", oSource:CommitCellEdit("NO"), AllTrim(HB_CStr(oSource:FieldGet(2))), Select()==nCaller
   oTable:Commit()
   oTable:Close()
   oOther:Close()
RETURN NIL

CLASS TDataSource
   DATA oDatabase
   DATA lBound INIT .F.
   DATA cLastError INIT ""
   DATA lDirty INIT .F.
   DATA nSyncBrowse INIT 10
   DATA nSyncGrid INIT 11
   DATA cBrowseMap INIT "|         2|         3|         1|"
   DATA cGridMap INIT "|         2|         3|         1|"
   DATA nViewRecordCount INIT 3
"""
PRODUCTION = [
    "New", "IsActive", "SourceAlias", "CheckActive", "CheckWritable",
    "CheckWritableRecord", "RecNo", "RecCount", "FieldCount", "FieldName",
    "FieldGet", "FieldLen", "CheckWriteResult", "FieldPut", "Save",
    "ViewCellStamp", "BeginCellEdit", "CancelCellEdit", "CommitCellEdit", "WriteViewCell",
]
MOCKS = """
METHOD CanNavigate() CLASS TDataSource
   IF ::lDirty
      RETURN .F.
   ENDIF
RETURN .T.

METHOD AfterMove(lReload) CLASS TDataSource
RETURN .T.
"""
def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler", required=True, type=Path)
    args = p.parse_args()
    source = (ROOT/"gui/datasource.prg").read_text()
    fields = source[source.index("   DATA nCellView"):source.index("   METHOD ViewCellStamp")]
    decs = []
    methods = []
    for name in PRODUCTION:
        m = re.search(rf"^METHOD {name}\([^\n]*\) CLASS TDataSource\n.*?^RETURN[^\n]*", source, re.M | re.S)
        assert m, name
        text = m.group(0)
        # B14D5 introduces an opt-in implementation of FieldGet.
        # This gate deliberately exercises the original DBF-only branch.
        if name == "FieldGet" and "#ifdef HR_DATASOURCE_UNIVERSAL" in text:
            full = source[m.start():source.index("\n#endif", m.end())]
            text = full.splitlines()[0] + "\n" + full.split("\n#else\n", 1)[1]
        decl = text.splitlines()[0].removesuffix(" CLASS TDataSource")
        decs.append("   "+decl+(" CONSTRUCTOR" if name=="New" else ""))
        methods.append(text)
    text = "\n\n".join(methods)
    for old, new in [
        ("HrGuiError()", "MockGuiError()"),
        ("HrGuiBrowseRowCount(", "MockRowCount("),
        ("HrGuiBrowseGetSelected(", "MockSelected("),
        ("UI_BrowseColCount(", "MockColCount("),
        ("UI_BrowseGetCell(", "MockGetCell("),
    ]:
        text = text.replace(old, new)
    helper = (ROOT/"gui/dbbrowse.prg").read_text()
    helper = helper[helper.index("FUNCTION HrDbBrowseMapRec"):helper.index("FUNCTION HrDbBrowseSyncSelection")]
    expected = """OPEN .T. .T.
BADROW -1
NUMERIC -1
WIDTH -1
WRONG_TYPE -1
CANCEL .T. 0 -1
DIRTY -1 OLD
WRITE 1 EDIT .T.
LOGIC 1 .F.
BEGIN .T.
STALE -1 EXT .T."""
    with tempfile.TemporaryDirectory(prefix="hr-b14d3-cell-linux-") as tmp:
        d = Path(tmp)
        for name, raw in fixtures().items():
            (d/name).write_bytes(raw)
        raw_prg = MAIN+fields+"\n".join(decs)+"\n   METHOD CanNavigate()\n   METHOD AfterMove(lReload)\nENDCLASS\n"+text+"\n"+MOCKS+"\n"+helper
        (d/"main.prg").write_text(raw_prg)
        cmd = [str(args.compiler.resolve()), str(d/"main.prg"), str(d/"test"),
               "--target=linux", "--external-as", "-DHR_DBF_ONLY",
               "-I"+str(ROOT/"gui")]
        for module in ("adoconnection", "dbftable"):
            cmd.append("--with="+str(ROOT/"gui"/(module+".prg")))
        build = subprocess.run(cmd, cwd=d, capture_output=True, text=True, timeout=180)
        assert build.returncode == 0, (build.stdout,build.stderr)
        run = subprocess.run([str(d/"test")],cwd=d,capture_output=True,text=True,timeout=60)
        assert run.returncode == 0 and not run.stderr, (run.returncode,run.stdout,run.stderr)
        assert normalized(run.stdout) == normalized(expected), (run.stdout, expected)
        raw = (d/"work.dbf").read_bytes()
        assert raw[161:174] == b" C EXT F   30", raw[161:174]
    print("PASS B14D3 production C/L writes on Linux DBF with mocked GUI, area and rejection paths")
if __name__ == "__main__":
    main()
