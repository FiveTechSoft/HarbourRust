// Native Windows gate for N/F/D/M cell edits and real on-disk storage.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource, oForm, oBrowse, oGrid, nCaller
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   nCaller := Select()
   oSource := TDataSource():New(oTable)
   DEFINE FORM oForm TITLE "B14D7" SIZE 650, 360
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,180 DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,180 DATASOURCE oSource
   ADD COLUMN "Num" OF oBrowse DATA "" WIDTH 70 ALIGN 0
   ADD COLUMN "Float" OF oBrowse DATA "" WIDTH 70 ALIGN 0
   ADD COLUMN "Date" OF oBrowse DATA "" WIDTH 70 ALIGN 0
   ADD COLUMN "Memo" OF oBrowse DATA "" WIDTH 70 ALIGN 0
   ADD COLUMN "Num" OF oGrid DATA "" WIDTH 70 ALIGN 0
   ADD COLUMN "Float" OF oGrid DATA "" WIDTH 70 ALIGN 0
   ADD COLUMN "Date" OF oGrid DATA "" WIDTH 70 ALIGN 0
   ADD COLUMN "Memo" OF oGrid DATA "" WIDTH 70 ALIGN 0
   ? "BIND", oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid), Select()==nCaller
   ? "BAD", oBrowse:EditDbCell(oSource,0,0,"12.345"), oGrid:EditDbCell(oSource,0,0,"123456.78"), oBrowse:EditDbCell(oSource,0,0,"1junk"), oGrid:EditDbCell(oSource,0,2,"20230229"), oBrowse:EditDbCell(oSource,0,3,Replicate("X",2049))
   ? "NUMBER", oBrowse:EditDbCell(oSource,0,0,"-12.34"), AllTrim(HB_CStr(oGrid:GetCell(0,0))), Select()==nCaller
   ? "FLOAT", oGrid:EditDbCell(oSource,0,1,45.67), AllTrim(HB_CStr(oBrowse:GetCell(0,1)))
   ? "DATE", oBrowse:EditDbCell(oSource,0,2,"20240229"), oSource:CellTextValue(3), Select()==nCaller
   ? "MEMO", oGrid:EditDbCell(oSource,0,3,"NEW MEMO"), AllTrim(HB_CStr(oBrowse:GetCell(0,3)))
   ? "BEGIN", oSource:BeginCellEdit(Int(oBrowse:hCpp),0,2)
   dbSelectArea(Int(oTable:nArea))
   FieldPut(3,SToD("19240229"))
   dbSelectArea(Int(nCaller))
   ? "STALE_CENTURY", oSource:CommitCellEdit("20300301"), oSource:CellTextValue(3)
   ? "REFRESH", oSource:RefreshViews()
   ? "EMPTY_DATE", oGrid:EditDbCell(oSource,0,2,""), Empty(oSource:FieldGet(3))
   ? "EMPTY_MEMO", oGrid:EditDbCell(oSource,0,3,""), Len(HB_CStr(oSource:FieldGet(4)))
   ? "FINAL", oGrid:EditDbCell(oSource,0,2,"20000102"), oBrowse:EditDbCell(oSource,0,3,"FINAL MEMO"), Select()==nCaller
   oForm:Destroy()
   oSource:Unbind()
   oTable:Close()
   oOther:Close()
RETURN NIL
