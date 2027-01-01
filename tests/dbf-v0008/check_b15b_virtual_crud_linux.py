"""Production B15B record-action methods on real DBF/NTX; mock GUI only.

The native gate check_b15b_virtual_crud.py exercises actual Win32 controls
and the real PostFormControls path. This Linux gate exercises record actions,
exclusive mode, selection and count guards, immediate writes and row ordering
using a small synthetic view; the bound form/save and repaint are mocked.
"""
import argparse
from pathlib import Path
import re
import subprocess
import tempfile
from check_b15b_virtual_crud import fixtures, verify, normalized, ROOT

NAMES = (
    "New", "IsActive", "CheckActive", "CheckWritable", "CheckWritableRecord",
    "RecNo", "RecCount", "FieldLen", "CheckWriteResult", "FieldPut", "Save",
    "Append", "Delete", "Recall", "VirtualRecordReady", "AppendViewRecord",
    "SaveViewRecord", "DeleteViewRecord", "RecallViewRecord",
)
FLAGS = {"HR_DBF_DATASOURCE_EDIT", "HR_DBF_DATASOURCE_SYNC", "HR_DBF_DATASOURCE_VIEWS",
         "HR_DBF_DATASOURCE_VIRTUAL", "HR_DBF_DATASOURCE_VIRTUAL_CRUD",
         "HR_DBF_DATASOURCE_CELL_EDIT", "HR_DBF_ONLY"}

MAIN = """
#include "hbclass.ch"
STATIC nMockRows := 0
STATIC nMockSelected := -1
FUNCTION MockMode(h)
RETURN h==10 .OR. h==11
FUNCTION MockRowCount(h)
RETURN nMockRows
FUNCTION MockSelected(h)
RETURN nMockSelected
FUNCTION MockError()
RETURN 0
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
   SET DELETED OFF
   ? "OPEN", oTable:Open(), oOther:Open()
   oOther:GoTo(2)
   nCaller := Select()
   oTable:CreateIndex("work.ntx","KEY")
   oTable:SetOrder(1)
   oTable:GoTop()
   oSource := TDataSource():New(oTable)
   oSource:AfterMove(.T.)
   ? "INITIAL",oSource:RecNo(),nMockSelected,nMockRows
   nMockSelected:=2
   ? "MISMATCH",oSource:DeleteViewRecord(10),oSource:RecNo()
   oSource:AfterMove(.T.)
   ? "WRONG_VIEW",oSource:AppendViewRecord(12),oSource:SaveViewRecord(12)
   oSource:nCellView:=10
   ? "CELL_PENDING",oSource:AppendViewRecord(10),oSource:SaveViewRecord(11)
   oSource:nCellView:=0
   ? "APPEND",oSource:AppendViewRecord(10),oSource:RecNo(),oSource:RecCount(),nMockSelected,nMockRows
   oSource:lMockDirty:=.T.
   ? "DIRTY",oSource:DeleteViewRecord(11),oSource:AppendViewRecord(10),oSource:RecNo()
   ? "SAVE",oSource:SaveViewRecord(11),oSource:RecNo(),nMockSelected,nMockRows,Select()==nCaller
   SET DELETED ON
   oTable:GoTo(3)
   oSource:AfterMove(.T.)
   ? "DELETE",oSource:DeleteViewRecord(11),oSource:RecCount(),nMockRows,oSource:RecNo(),Select()==nCaller
   ? "RECALL_LIVE",oSource:RecallViewRecord(10)
   SET DELETED OFF
   oTable:GoTo(3)
   oSource:AfterMove(.T.)
   ? "RECALL",oSource:RecallViewRecord(10),oTable:Deleted(),nMockRows
   oTable:GoTo(2)
   oSource:AfterMove(.T.)
   ? "DELETE_FLAG",oSource:DeleteViewRecord(10),oSource:Save()
   oTable:GoTo(2)
   oSource:AfterMove(.T.)
   ? "ALREADY",oTable:Deleted(),oSource:DeleteViewRecord(10)
   SET DELETED ON
   ? "STALE_COUNT",oSource:AppendViewRecord(11),oSource:RecCount()
   SET DELETED OFF
   oSource:AfterMove(.T.)
   oTable:GoBottom()
   oTable:Skip(1)
   oSource:AfterMove(.T.)
   ? "EOF",oTable:Eof(),oSource:DeleteViewRecord(11),oSource:SaveViewRecord(10)
   ? "OTHER",oOther:RecNo(),Select()==nCaller
   oTable:Close()
   oOther:Close()
RETURN NIL

CLASS TDataSource
   DATA oDatabase
   DATA lBound INIT .F.
   DATA cLastError INIT ""
   DATA lVirtualViews INIT .T.
   DATA lSyncBusy INIT .F.
   DATA lMockDirty INIT .F.
   DATA nVirtualRows INIT 0
   DATA nViewRecordCount INIT 0
   DATA nSyncBrowse INIT 10
   DATA nSyncGrid INIT 11
   DATA nCellView INIT 0
   DATA cBrowseMap INIT "|"
   DATA cGridMap INIT "|"
"""
MOCK = """
METHOD CanNavigate() CLASS TDataSource
   IF ::lMockDirty
      RETURN .F.
   ENDIF
RETURN .T.

METHOD AfterMove(lReload) CLASS TDataSource
   ::nVirtualRows := Int(::oDatabase:KeyCount())
   ::nViewRecordCount := Int(::RecCount())
   nMockRows := Int(::nVirtualRows)
   nMockSelected := Int(::oDatabase:KeyNo())-1
RETURN .T.

METHOD SaveControls() CLASS TDataSource
   IF !::FieldPut(1,"D") .OR. !::FieldPut(2,"NEW") .OR. !::FieldPut(3,.T.)
      RETURN -1
   ENDIF
   IF !::Save()
      RETURN -1
   ENDIF
   ::lMockDirty := .F.
   IF !::AfterMove(.T.)
      RETURN -2
   ENDIF
RETURN 3
"""
EXPECTED = """
OPEN .T. .T.
INITIAL 2 0 3
MISMATCH .F. 2
WRONG_VIEW .F. -1
CELL_PENDING .F. -1
APPEND .T. 4 4 0 4
DIRTY .F. .F. 4
SAVE 3 4 3 4 .T.
DELETE .T. 4 3 1 .T.
RECALL_LIVE .F.
RECALL .T. .F. 4
DELETE_FLAG .T. .T.
ALREADY .T. .F.
STALE_COUNT .F. 4
EOF .T. .F. -1
OTHER 2 .T.
"""


def preprocess(text):
    result, parents = [], []
    active = True
    for line in text.splitlines():
        m = re.match(r"^\s*#(ifdef|ifndef)\s+(\w+)", line)
        if m:
            condition = (m.group(2) in FLAGS) == (m.group(1) == "ifdef")
            parents.append((active, condition))
            active = active and condition
        elif re.match(r"^\s*#else\b", line):
            parent, condition = parents[-1]
            active = parent and not condition
        elif re.match(r"^\s*#endif\b", line):
            active, _ = parents.pop()
        elif active:
            result.append(line)
    assert not parents
    return "\n".join(result)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, type=Path)
    args = parser.parse_args()
    text = preprocess((ROOT / "gui/datasource.prg").read_text())
    methods, decls = [], []
    for name in NAMES:
        m = re.search(rf"^METHOD {name}\([^\n]*\) CLASS TDataSource\n.*?^RETURN[^\n]*", text, re.M | re.S)
        assert m, name
        method = m.group(0)
        decl = method.splitlines()[0].removesuffix(" CLASS TDataSource")
        decls.append("   " + decl + (" CONSTRUCTOR" if name == "New" else ""))
        methods.append(method)
    extracted = "\n\n".join(methods)
    for before, after in [("HrGuiVirtualMode(", "MockMode("),
                          ("HrGuiBrowseRowCount(", "MockRowCount("),
                          ("HrGuiBrowseGetSelected(", "MockSelected("),
                          ("HrGuiError()", "MockError()")]:
        extracted = extracted.replace(before, after)
    with tempfile.TemporaryDirectory(prefix="hr-b15b-crud-linux-") as tmp:
        directory = Path(tmp)
        original = fixtures()
        for name, raw in original.items():
            (directory / name).write_bytes(raw)
        prg = directory / "main.prg"
        prg.write_text(MAIN + "\n".join(decls) + "\n   METHOD CanNavigate()\n   METHOD AfterMove(lReload)\n   METHOD SaveControls()\nENDCLASS\n" + extracted + "\n" + MOCK)
        cmd = [str(args.compiler.resolve()), str(prg), str(directory / "test"),
               "--target=linux", "--external-as", "-DHR_DBF_ONLY",
               "-I" + str(ROOT / "gui")]
        cmd += ["--with=" + str(ROOT / "gui" / (m + ".prg")) for m in ("adoconnection", "dbftable")]
        build = subprocess.run(cmd, cwd=directory, capture_output=True, text=True, timeout=180)
        assert build.returncode == 0, (build.stdout, build.stderr)
        ran = subprocess.run([str(directory / "test")], cwd=directory, capture_output=True, text=True, timeout=60)
        assert ran.returncode == 0 and not ran.stderr, (ran.returncode, ran.stdout, ran.stderr)
        assert normalized(ran.stdout) == normalized(EXPECTED), (ran.stdout, EXPECTED)
        verify(directory, original)
    print("PASS B15B Linux real DBF/NTX record methods (synthetic selection, dirty form/repaint, bytes)")

if __name__ == "__main__":
    main()
