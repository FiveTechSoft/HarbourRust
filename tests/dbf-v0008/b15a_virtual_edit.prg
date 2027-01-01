// Real DBF/NTX, virtual cell writes by selected physical record.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource,oForm,oBrowse,oGrid,nCaller := 0
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   nCaller := Select()
   oTable:CreateIndex("work.ntx","KEY")
   oTable:SetOrder(1)
   oTable:GoTo(2)
   oSource := TDataSource():New(oTable)
   DEFINE FORM oForm TITLE "B15A Virtual edit" SIZE 640,340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,180 VIRTUAL DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,180 VIRTUAL DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Cat" OF oBrowse DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Activo" OF oBrowse DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Num" OF oBrowse DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Cat" OF oGrid DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Activo" OF oGrid DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Num" OF oGrid DATA "" WIDTH 60 ALIGN 0
   ? "BIND", oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid), oBrowse:RowCount(), oGrid:RowCount()
   ? "GUARD", oBrowse:EditDbCell(oSource,1,1,"NO"), oGrid:EditDbCell(oSource,0,4,"X"), oBrowse:EditDbCell(oSource,0,1,"TOOLONG")
   ? "WRITE", oBrowse:EditDbCell(oSource,0,1,"EDIT"), AllTrim(HB_CStr(oGrid:GetCell(0,1))), oSource:RecNo(), Select()==nCaller
   ? "BEGIN", oSource:BeginCellEdit(Int(oBrowse:hCpp),0,1)
   oTable:FieldPut(2,"ALT")
   ? "STALE", oSource:CommitCellEdit("NO"), AllTrim(HB_CStr(oGrid:GetCell(0,1)))
   ? "REFRESH", oSource:RefreshViews()
   ? "CANCEL", oSource:BeginCellEdit(Int(oGrid:hCpp),0,1), oSource:CancelCellEdit(), oSource:CommitCellEdit("NO")
   ? "REORDER", oGrid:EditDbCell(oSource,0,0,"D"), oSource:RecNo(), oBrowse:Selected(), oGrid:Selected(), AllTrim(HB_CStr(oBrowse:GetCell(2,0)))
   ? "NUM", oBrowse:EditDbCell(oSource,2,3,42), AllTrim(HB_CStr(oGrid:GetCell(2,3)))
   ? "MOVE", oSource:MoveFirst(), oSource:RecNo(), oBrowse:Selected()
   ? "LOGIC", oGrid:EditDbCell(oSource,0,2,.F.), oSource:FieldGet(3), Select()==nCaller
   ? "BOUNDARY",oSource:MoveLast(),oSource:MoveNext(),oBrowse:EditDbCell(oSource,2,1,"NO")
   oSource:Unbind()
   ? "UNBOUND", oBrowse:EditDbCell(oSource,0,1,"NO")
   oForm:Destroy()
   oTable:Commit()
   oTable:Close()
   oOther:Close()
RETURN NIL
