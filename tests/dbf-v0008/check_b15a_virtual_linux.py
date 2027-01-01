"""Production B15A validation/writes, real DBF/NTX on Linux; mock GUI only."""
import argparse,re,subprocess,tempfile
from pathlib import Path
from check_b14d3_cell_linux import PRODUCTION
from check_b15a_virtual_edit import INITIAL,DIRECT_EXPECTED,verify,ROOT,normalized
from check_b14d1_datasource_post import make_table

MAIN="""
#include "hbclass.ch"
STATIC nMockArea := 0
STATIC nMockSel := 0
STATIC nMockRows := 3
FUNCTION MockGuiError()
RETURN 0
FUNCTION MockRowCount(h)
RETURN nMockRows
FUNCTION MockSelected(h)
RETURN nMockSel
FUNCTION MockColCount(h)
RETURN 4
FUNCTION MockGetCell(h,row,col)
   LOCAL nPrevious := Select()
   dbSelectArea(Int(nMockArea))
RETURN HrDbVirtualCell(nPrevious,row,col)
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource,nCaller := 0
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN",oTable:Open(),oOther:Open()
   nMockArea := Int(oTable:nArea)
   nCaller := Select()
   oTable:CreateIndex("work.ntx","KEY")
   oTable:SetOrder(1)
   oTable:GoTo(2)
   oSource := TDataSource():New(oTable)
   ? "GUARD",oSource:WriteViewCell(10,1,1,"NO"),oSource:WriteViewCell(11,0,4,"X"),oSource:WriteViewCell(10,0,1,"TOOLONG")
   ? "WRITE",oSource:WriteViewCell(10,0,1,"EDIT"),AllTrim(MockGetCell(11,0,1)),oSource:RecNo(),Select()==nCaller
   ? "BEGIN",oSource:BeginCellEdit(10,0,1)
   oTable:FieldPut(2,"ALT")
   ? "STALE",oSource:CommitCellEdit("NO"),AllTrim(MockGetCell(11,0,1))
   ? "DIRTY",oSource:BeginCellEdit(10,0,1)
   oSource:lDirty := .T.
   ? "DIRTY_REJECT",oSource:CommitCellEdit("NO")
   oSource:lDirty := .F.
   ? "SCOPE",oSource:BeginCellEdit(10,0,1)
   oTable:SetScope(0,"B")
   ? "SCOPE_REJECT",oSource:CommitCellEdit("NO")
   oTable:ClearScope(0)
   oTable:GoTo(2)
   ? "ORDER",oSource:BeginCellEdit(10,0,1)
   oTable:SetOrder(0)
   ? "ORDER_REJECT",oSource:CommitCellEdit("NO")
   oTable:SetOrder(1)
   oTable:GoTo(2)
   ? "CANCEL",oSource:BeginCellEdit(11,0,1),oSource:CancelCellEdit(),oSource:CommitCellEdit("NO")
   ? "REORDER",oSource:WriteViewCell(11,0,0,"D"),oSource:RecNo(),nMockSel,AllTrim(MockGetCell(10,2,0))
   ? "NUM",oSource:WriteViewCell(10,2,3,42),AllTrim(MockGetCell(11,2,3))
   oTable:KeyGoTo(1)
   nMockSel:=0
   ? "LOGIC",oSource:WriteViewCell(11,0,2,.F.),oSource:FieldGet(3),Select()==nCaller
   oTable:GoBottom()
   oTable:Skip(1)
   ? "EOF",oSource:WriteViewCell(10,2,1,"NO")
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
   DATA cBrowseMap INIT "|"
   DATA cGridMap INIT "|"
   DATA nViewRecordCount INIT 3
   DATA lVirtualViews INIT .T.
   DATA nVirtualRows INIT 3
"""
MOCKS="""
METHOD CanNavigate() CLASS TDataSource
   IF ::lDirty
      RETURN .F.
   ENDIF
RETURN .T.
METHOD AfterMove(lReload) CLASS TDataSource
   nMockRows := Int(::oDatabase:KeyCount())
   ::nVirtualRows := nMockRows
   nMockSel := Int(::oDatabase:KeyNo())-1
RETURN .T.
"""
EXPECTED="""OPEN .T. .T.
GUARD -1 -1 -1
WRITE 1 EDIT 2 .T.
BEGIN .T.
STALE -1 ALT
DIRTY .T.
DIRTY_REJECT -1
SCOPE .T.
SCOPE_REJECT -1
ORDER .T.
ORDER_REJECT -1
CANCEL .T. 0 -1
REORDER 1 2 2 D
NUM 1 42
LOGIC 1 .F. .T.
EOF -1"""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",required=True,type=Path)
    a=p.parse_args()
    s=(ROOT/"gui/datasource.prg").read_text()
    fields=s[s.index("   DATA nCellView"):s.index("   METHOD ViewCellStamp")]
    methods=[];decs=[]
    for name in PRODUCTION+["VirtualEditHitValid","CellTextValue","EnterDataArea"]:
        m=re.search(rf"^METHOD {name}\([^\n]*\) CLASS TDataSource\n.*?^RETURN[^\n]*",s,re.M|re.S)
        assert m,name
        text=m.group(0)
        if name=="FieldGet" and "#ifdef HR_DATASOURCE_UNIVERSAL" in text:
            full=s[m.start():s.index("\n#endif",m.end())]
            text=full.splitlines()[0]+"\n"+full.split("\n#else\n",1)[1]
        decs.append("   "+text.splitlines()[0].removesuffix(" CLASS TDataSource")+(" CONSTRUCTOR" if name=="New" else ""))
        methods.append(text)
    text="\n\n".join(methods)
    for old,new in [("HrGuiError()","MockGuiError()"),("HrGuiBrowseRowCount(","MockRowCount("),("HrGuiBrowseGetSelected(","MockSelected("),("UI_BrowseColCount(","MockColCount("),("UI_BrowseGetCell(","MockGetCell(")]:
        text=text.replace(old,new)
    helper=(ROOT/"gui/dbbrowse.prg").read_text()
    map_body=helper[helper.index("FUNCTION HrDbBrowseMapRec"):helper.index("FUNCTION HrDbBrowseSyncSelection")]
    virtual_body=helper[helper.index("#ifdef HR_DBF_DATASOURCE_VIRTUAL\n// Read only one requested cell"):]
    ext=s[s.index("FUNCTION HrDbValidCellNumber"):s.index("\n#endif\n#endif",s.index("FUNCTION HrDbValidCellMemo"))]
    with tempfile.TemporaryDirectory(prefix="hr-b15a-linux-") as tmp:
        d=Path(tmp);prg=d/"main.prg";exe=d/"test"
        original=make_table(INITIAL)
        (d/"work.dbf").write_bytes(original)
        (d/"other.dbf").write_bytes(make_table([("X","ONE",True,1)]))
        prg.write_text(MAIN+fields+"\n".join(decs)+"\n   METHOD CanNavigate()\n   METHOD AfterMove(lReload)\nENDCLASS\n"+text+"\n"+MOCKS+"\n"+map_body+"\n"+ext+"\n"+virtual_body)
        cmd=[str(a.compiler.resolve()),str(prg),str(exe),"--target=linux","--external-as","-DHR_DBF_ONLY","-DHR_DBF_DATASOURCE_EXTENDED_CELLS","-DHR_DBF_DATASOURCE_VIRTUAL","-DHR_DBF_DATASOURCE_VIRTUAL_EDIT","-I"+str(ROOT/"gui")]
        cmd += ["--with="+str(ROOT/"gui"/(m+".prg")) for m in ("adoconnection","dbftable")]
        b=subprocess.run(cmd,cwd=d,capture_output=True,text=True,timeout=180)
        assert b.returncode==0,(b.stdout,b.stderr)
        r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=60)
        assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
        assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
        verify(d,original,DIRECT_EXPECTED)
        print("PASS B15A Linux real DBF/NTX with mock GUI (stale record, order/scope, dirty/cancel, indexed key reorder, numeric/logical writes, original caller area, persisted bytes)")
if __name__=="__main__": main()
