"""Real DBF+DBT, production extended cell methods, mock only Windows controls."""
import argparse, re, subprocess, tempfile
from pathlib import Path
from check_b14d3_cell_linux import PRODUCTION, MOCKS
from check_b14d7_extended_cells import fixtures, verify, normalized, ROOT

MAIN = """
#include "hbclass.ch"
STATIC nNum := 0
STATIC nFloat := 0
STATIC nDate := 0
STATIC nMemo := 0
FUNCTION MockGuiError()
RETURN 0
FUNCTION MockRowCount(h)
RETURN 1
FUNCTION MockSelected(h)
RETURN 0
FUNCTION MockColCount(h)
RETURN 4
FUNCTION MockGetCell(h,row,col)
   IF col==0
      IF nNum==0
         RETURN "    1.23"
      ENDIF
      RETURN "  -12.34"
   ELSEIF col==1
      IF nFloat==0
         RETURN "    2.34"
      ENDIF
      RETURN "   45.67"
   ELSEIF col==2
      IF nDate==0
         RETURN "01/02/24"
      ELSEIF nDate==1
         RETURN "02/29/24"
      ELSE
         RETURN "  /  /  "
      ENDIF
   ELSE
      IF nMemo==0
         RETURN "OLD"
      ELSEIF nMemo==1
         RETURN "NEW MEMO"
      ELSE
         RETURN ""
      ENDIF
   ENDIF
RETURN ""
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource,nCaller
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   nCaller:=Select()
   oSource := TDataSource():New(oTable)
   ? "BAD",oSource:WriteViewCell(10,0,0,"12.345"),oSource:WriteViewCell(11,0,0,"123456.78"),oSource:WriteViewCell(10,0,0,"1junk"),oSource:WriteViewCell(11,0,2,"20230229"),oSource:WriteViewCell(10,0,3,Replicate("X",2049))
   ? "NUMBER",oSource:WriteViewCell(10,0,0,"-12.34"),oSource:CellTextValue(1),Select()==nCaller
   nNum:=1
   ? "FLOAT",oSource:WriteViewCell(11,0,1,45.67),oSource:CellTextValue(2)
   nFloat:=1
   ? "DATE",oSource:WriteViewCell(10,0,2,"20240229"),oSource:CellTextValue(3),Select()==nCaller
   nDate:=1
   ? "MEMO",oSource:WriteViewCell(11,0,3,"NEW MEMO"),oSource:CellTextValue(4)
   nMemo:=1
   ? "BEGIN",oSource:BeginCellEdit(10,0,2)
   dbSelectArea(Int(oTable:nArea))
   FieldPut(3,SToD("19240229"))
   dbSelectArea(Int(nCaller))
   ? "STALE_CENTURY",oSource:CommitCellEdit("20300301"),oSource:CellTextValue(3)
   ? "EMPTY_DATE",oSource:WriteViewCell(11,0,2,""),Empty(oSource:FieldGet(3))
   nDate:=2
   ? "EMPTY_MEMO",oSource:WriteViewCell(11,0,3,""),Len(HB_CStr(oSource:FieldGet(4)))
   nMemo:=2
   ? "FINAL",oSource:WriteViewCell(11,0,2,"20000102"),oSource:WriteViewCell(10,0,3,"FINAL MEMO"),Select()==nCaller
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
   DATA cBrowseMap INIT "|         1|"
   DATA cGridMap INIT "|         1|"
   DATA nViewRecordCount INIT 1
"""

EXPECTED="""OPEN .T. .T.
BAD -1 -1 -1 -1 -1
NUMBER 1 -12.34 .T.
FLOAT 1 45.67
DATE 1 20240229 .T.
MEMO 1 NEW MEMO
BEGIN .T.
STALE_CENTURY -1 19240229
EMPTY_DATE 1 .T.
EMPTY_MEMO 1 0
FINAL 1 1 .T."""
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--compiler",type=Path,required=True); a=p.parse_args()
    s=(ROOT/"gui/datasource.prg").read_text()
    fields=s[s.index("   DATA nCellView"):s.index("   METHOD ViewCellStamp")]
    methods=[]; decs=[]
    for name in PRODUCTION+["CellTextValue","EnterDataArea"]:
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
    helper=helper[helper.index("FUNCTION HrDbBrowseMapRec"):helper.index("FUNCTION HrDbBrowseSyncSelection")]
    ext=s[s.index("FUNCTION HrDbValidCellNumber"):s.index("\n#endif\n#endif",s.index("FUNCTION HrDbValidCellMemo"))]
    with tempfile.TemporaryDirectory(prefix="hr-b14d7-linux-") as tmp:
        d=Path(tmp); original=fixtures()
        for k,v in original.items(): (d/k).write_bytes(v)
        prg=d/"main.prg";exe=d/"test"
        prg.write_text(MAIN+fields+"\n".join(decs)+"\n   METHOD CanNavigate()\n   METHOD AfterMove(lReload)\nENDCLASS\n"+text+"\n"+MOCKS+"\n"+helper+"\n"+ext)
        cmd=[str(a.compiler.resolve()),str(prg),str(exe),"--target=linux","--external-as","-DHR_DBF_ONLY","-DHR_DBF_DATASOURCE_EXTENDED_CELLS","-I"+str(ROOT/"gui")]+["--with="+str(ROOT/"gui"/(m+".prg")) for m in ("adoconnection","dbftable")]
        b=subprocess.run(cmd,cwd=d,capture_output=True,text=True,timeout=180)
        assert b.returncode==0,(b.stdout,b.stderr)
        r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=60)
        assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
        assert normalized(r.stdout)==normalized(EXPECTED),(r.stdout,EXPECTED)
        verify(d,original)
        print("PASS B14D7 Linux real DBF/DBT, mocked GUI, N/F/D/M, stale century and persisted bytes")
if __name__=="__main__": main()
