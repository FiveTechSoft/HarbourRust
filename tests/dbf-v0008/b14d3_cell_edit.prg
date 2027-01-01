// Native GUI gate, synthetic DBFs, C/L direct editing in indexed order.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource, oSecond, oForm, oBrowse, oGrid, hEdit, hLabel, nCaller
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   oOther:GoTo(2)
   nCaller := Select()
   oTable:CreateIndex("work.ntx","KEY")
   oTable:SetOrder(1)
   oTable:GoTo(1)
   oSource := TDataSource():New(oTable)
   oSecond := TDataSource():New(oOther)
   DEFINE FORM oForm TITLE "B14D3" SIZE 640, 340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,120 DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,120 DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Cat" OF oBrowse DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Activo" OF oBrowse DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Num" OF oBrowse DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Cat" OF oGrid DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Activo" OF oGrid DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Num" OF oGrid DATA "" WIDTH 60 ALIGN 0
   hLabel := UI_DBTextNew(oForm:hCpp, "", 10,150,100,24)
   hEdit := UI_DBEditNew(oForm:hCpp, "", 10,180,100,24)
   ? "FIELDS", HrGuiDbBind(hLabel,1,1), HrGuiDbBind(hEdit,2,2)
   ? "BIND", oSource:BindForm(oForm), oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid), Select()==nCaller
   ? "ORDER", oBrowse:RowCount(), AllTrim(HB_CStr(oBrowse:GetCell(0,0))), oBrowse:Selected(), oGrid:Selected(), oSource:RecNo()
   ? "EDIT_C", oBrowse:EditDbCell(oSource, 2, 1, "EDIT"), AllTrim(HB_CStr(oSource:FieldGet(2))), AllTrim(HB_CStr(oGrid:GetCell(2,1))), AllTrim(HB_CStr(UI_GetProp(hEdit,"cText"))), Select()==nCaller
   ? "EDIT_L", oGrid:EditDbCell(oSource, 2, 2, .F.), oSource:FieldGet(3), AllTrim(HB_CStr(oBrowse:GetCell(2,2))), Select()==nCaller
   ? "BAD", oBrowse:EditDbCell(oSource, 2, 1, "LONGER"), oGrid:EditDbCell(oSource, 2, 1, .T.), oGrid:EditDbCell(oSource, 2, 3, "99"), oBrowse:EditDbCell(oSource, 0, 1, "NO"), AllTrim(HB_CStr(oSource:FieldGet(2)))
   ? "CANCEL", oSource:BeginCellEdit(Int(oBrowse:hCpp), 2, 1), oSource:CancelCellEdit(), oSource:CommitCellEdit("NO"), AllTrim(HB_CStr(oSource:FieldGet(2)))
   UI_SetProp(hEdit, "cText", "DIRT")
   ? "DIRTY", oGrid:EditDbCell(oSource, 2, 1, "NO"), AllTrim(HB_CStr(UI_GetProp(hEdit,"cText"))), AllTrim(HB_CStr(oSource:FieldGet(2)))
   ? "DISCARD", oSource:RefreshControls()
   ? "STALE_BEGIN", oSource:BeginCellEdit(Int(oBrowse:hCpp), 2, 1)
   oTable:FieldPut(2,"EXT")
   ? "STALE_COMMIT", oSource:CommitCellEdit("NO"), AllTrim(HB_CStr(oSource:FieldGet(2))), Select()==nCaller
   ? "REFRESH", oSource:RefreshControls(), oSource:RefreshViews()
   ? "EDIT_AGAIN", oGrid:EditDbCell(oSource, 2, 1, "NEW"), AllTrim(HB_CStr(oBrowse:GetCell(2,1)))
   ? "NAV_BEGIN", oSource:BeginCellEdit(Int(oBrowse:hCpp), 2, 1), oSource:MoveFirst(), oSource:CommitCellEdit("NO"), oSource:RecNo()
   ? "UNBOUND", oGrid:EditDbCell(oSecond, 0, 1, "NO"), Select()==nCaller
   // Compile the real modal editor callbacks, but do not open a dialog
   // in the automatic native test. Manual: compile with HR_DBF_CELL_MANUAL.
#ifdef HR_DBF_CELL_MANUAL
   @ 220,10 BUTTON "Editar categoria Browse" OF oForm SIZE 230,32 ACTION oBrowse:PromptDbCell(oSource,1)
   @ 220,255 BUTTON "Editar activo Grid" OF oForm SIZE 230,32 ACTION oGrid:PromptDbCell(oSource,2)
   oForm:Center()
   ACTIVATE FORM oForm
#else
   IF nCaller < 0
      ? oBrowse:PromptDbCell(oSource,1), oGrid:PromptDbCell(oSource,2)
   ENDIF
   oForm:Destroy()
#endif
   oSource:Unbind()
   oTable:Close()
   oOther:Close()
RETURN NIL
