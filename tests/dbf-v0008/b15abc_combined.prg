#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource, oForm, oBrowse, oGrid, nCaller := 0, nRow := 0
   SET DELETED OFF
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   nCaller := Select()
   oTable:CreateIndex("work.ntx", "KEY")
   oTable:SetOrder(0)
   oTable:GoTo(1)
   oSource := TDataSource():New(oTable)
   DEFINE FORM oForm TITLE "B15 ABC virtual DBF" SIZE 640,340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,180 VIRTUAL DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,180 VIRTUAL DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Categoria" OF oBrowse DATA "" WIDTH 100 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Categoria" OF oGrid DATA "" WIDTH 100 ALIGN 0
   ? "BIND", oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid)
   ? "ORDER", oSource:SetOrder(1), AllTrim(HB_CStr(oGrid:GetCell(0,0)))
   ? "SEARCH", oSource:Search("B"), oSource:RecNo(), oBrowse:Selected(), oGrid:Selected()
   ? "FILTER", oSource:FilterBy(1,"=","B"), oBrowse:RowCount(), oGrid:RowCount()
   ? "EDIT", oBrowse:EditDbCell(oSource,0,1,"EDIT"), AllTrim(HB_CStr(oGrid:GetCell(0,1))), oSource:RecNo()
   ? "CLEAR", oSource:ClearFilter(), oBrowse:RowCount()
   ? "SEEK_B", oSource:Search("B"), oSource:RecNo()
   ? "DELETE", oGrid:DeleteDbRecord(oSource)
   ? "SEEK_DELETED", oSource:Search("B"), oTable:Deleted()
   ? "RECALL", oBrowse:RecallDbRecord(oSource), oTable:Deleted()
   ? "NATURAL", oSource:SetOrder(0)
   ? "APPEND", oGrid:AppendDbRecord(oSource), oSource:RecCount(), oBrowse:RowCount()
   nRow := Int(oGrid:Selected())
   ? "NEW_ROW", nRow, oSource:RecNo()
   ? "NEW_KEY", oGrid:EditDbCell(oSource,nRow,0,"D")
   ? "NEW_CAT", oBrowse:EditDbCell(oSource,nRow,1,"ADD")
   ? "SYNC", AllTrim(HB_CStr(oGrid:GetCell(nRow,0))), AllTrim(HB_CStr(oBrowse:GetCell(nRow,1))), oGrid:Selected(), oBrowse:Selected(), Select()==nCaller
   oSource:Unbind()
   oForm:Destroy()
   oTable:Close()
   oOther:Close()
RETURN NIL
