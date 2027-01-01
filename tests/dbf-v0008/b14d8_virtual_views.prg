#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource := TDataSource():New(oTable)
   LOCAL oForm,oBrowse,oGrid,nCaller := 0
   oTable:cFileName := "large.dbf"
   oTable:cAlias := "LARGE"
   oTable:cRDD := "DBFNTX"
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN",oTable:Open(),oOther:Open()
   nCaller := Select()
   oTable:GoTo(777777)
   DEFINE FORM oForm TITLE "B14D8 Virtual DBF" SIZE 640,340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,120 VIRTUAL DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,120 VIRTUAL DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 90 ALIGN 0
   ? "MODE",HrGuiVirtualMode(Int(oBrowse:hCpp)),HrGuiVirtualMode(Int(oGrid:hCpp))
   ? "BIND",oSource:BindBrowse(oBrowse),oSource:BindGrid(oGrid),oBrowse:RowCount(),oGrid:RowCount()
   ? "READ",AllTrim(HB_CStr(oBrowse:GetCell(0,0))),AllTrim(HB_CStr(oGrid:GetCell(999999,0))),oSource:RecNo(),Select()==nCaller
   ? "GOTO",oSource:MoveLast(),oSource:RecNo(),oBrowse:Selected(),oGrid:Selected()
   oGrid:Select(123456)
   ? "SEL",oSource:AcceptGridSelection(),oSource:RecNo(),oBrowse:Selected(),oGrid:Selected()
   ? "EOF",oSource:MoveLast(),oSource:MoveNext(),oSource:Eof(),oBrowse:Selected(),oGrid:Selected()
   ? "BACK",oSource:MovePrev(),oSource:RecNo(),oBrowse:Selected()
   ? "NO_EDIT",oSource:SetPageSize(128),oSource:GoToPage(1),oBrowse:EditDbCell(oSource,999999,0,"NO")
   oSource:Unbind()
   ? "UNBIND",oBrowse:RowCount(),oGrid:RowCount(),Select()==nCaller
   oForm:Destroy()
   oTable:Close()
   oOther:Close()
RETURN NIL
