// Native Win64 owner-data views: only temporary test tables.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource, oSecond, oForm, oBrowse, oGrid, hKey, hCat, hActive, nCaller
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
   oSecond := TDataSource():New(oOther)
   DEFINE FORM oForm TITLE "B15B Virtual CRUD" SIZE 640,340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,120 VIRTUAL DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,120 VIRTUAL DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Categoria" OF oBrowse DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Categoria" OF oGrid DATA "" WIDTH 90 ALIGN 0
   hKey := UI_DBEditNew(oForm:hCpp, "", 10,160,100,24)
   hCat := UI_DBEditNew(oForm:hCpp, "", 10,190,100,24)
   hActive := UI_DBCheckBoxNew(oForm:hCpp, "Activo", 10,220,120,24)
   ? "BIND", HrGuiDbBind(hKey,1,2), HrGuiDbBind(hCat,2,2), HrGuiDbBind(hActive,3,4), oSource:BindForm(oForm), oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid)
   ? "INITIAL", oSource:RecNo(), oBrowse:Selected(), oGrid:Selected(), oBrowse:RowCount(), AllTrim(HB_CStr(oBrowse:GetCell(0,0)))
   ? "WRONG", oBrowse:AppendDbRecord(oSecond), oGrid:SaveDbRecord(oSecond), oBrowse:DeleteDbRecord(oSecond)
   oGrid:Select(2)
   ? "MISMATCH", oGrid:DeleteDbRecord(oSource), oSource:RecNo(), oSource:SyncViews()
   // Append positions the blank row; save all three bound fields at once.
   ? "APPEND", oBrowse:AppendDbRecord(oSource), oSource:RecNo(), oSource:RecCount(), oBrowse:RowCount(), oGrid:RowCount(), oBrowse:Selected(), oGrid:Selected(), Select()==nCaller
   UI_SetProp(hKey,"cText","D")
   UI_SetProp(hCat,"cText","NEW")
   UI_SetProp(hActive,"lChecked",.T.)
   // A navigation/delete/append request cannot overwrite pending form edits.
   ? "DIRTY", oGrid:DeleteDbRecord(oSource), oGrid:AppendDbRecord(oSource), oSource:RecNo(), AllTrim(HB_CStr(UI_GetProp(hCat,"cText")))
   ? "SAVE", oGrid:SaveDbRecord(oSource), oSource:RecNo(), oBrowse:Selected(), oGrid:Selected(), AllTrim(HB_CStr(oBrowse:GetCell(3,0))), AllTrim(HB_CStr(oGrid:GetCell(3,1))), Select()==nCaller
   // Invalid data rejects before any field is written.
   UI_SetProp(hKey,"cText","TOOLONG")
   ? "INVALID", oBrowse:SaveDbRecord(oSource), AllTrim(HB_CStr(oSource:FieldGet(1))), oSource:RefreshControls()
   // Delete one record in NTX order using the second bound view.
   SET DELETED ON
   ? "BEFORE_DELETE", oSource:RefreshViews(), oSource:GoTo(3), oBrowse:Selected(), oGrid:Selected()
   ? "DELETE", oGrid:DeleteDbRecord(oSource), oSource:RecCount(), oBrowse:RowCount(), oGrid:RowCount(), AllTrim(HB_CStr(oBrowse:GetCell(1,0))), oSource:RecNo(), Select()==nCaller
   // A hidden deleted record cannot be recalled by selecting another row.
   ? "RECALL_LIVE", oBrowse:RecallDbRecord(oSource)
   SET DELETED OFF
   ? "REAPPEAR", oSource:RefreshViews(), oSource:GoTo(3), oTable:Deleted(), oBrowse:Selected(), oGrid:Selected()
   ? "RECALL", oBrowse:RecallDbRecord(oSource), oTable:Deleted(), oGrid:RowCount()
   // Delete record A, leaving its physical flag on disk.
   ? "DELETE_FLAG", oSource:GoTo(2), oBrowse:DeleteDbRecord(oSource), oSource:Save()
   oSource:GoTo(2)
   ? "ALREADY", oTable:Deleted(), oBrowse:DeleteDbRecord(oSource)
   // External visibility changes require a refresh even if RecCount is unchanged.
   SET DELETED ON
   ? "STALE_COUNT", oBrowse:AppendDbRecord(oSource), oSource:RecCount()
   SET DELETED OFF
   oSource:RefreshViews()
   // EOF/no selected record cannot be used for record writes.
   oSource:MoveLast()
   oSource:MoveNext()
   ? "EOF", oSource:Eof(), oGrid:DeleteDbRecord(oSource), oBrowse:SaveDbRecord(oSource)
   oSource:MoveFirst()
   ? "READONLY", oSource:Bind(oOther), oBrowse:AppendDbRecord(oSource), oGrid:SaveDbRecord(oSource), oGrid:DeleteDbRecord(oSource)
   ? "BACK", oSource:Bind(oTable), oSource:RecCount()
   ? "UNBIND", oSource:UnbindGrid(), oGrid:AppendDbRecord(oSource), oSource:UnbindBrowse(), oSource:UnbindForm(), oOther:RecNo(), Select()==nCaller
   oForm:Destroy()
   oSource:Unbind()
   oTable:Close()
   oOther:Close()
RETURN NIL
