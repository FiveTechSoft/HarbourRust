// Native GUI gate; no user DBFs. Physical records C,A,B, indexed view A,B,C.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oEmpty := TDBFTable():New()
   LOCAL oSource, oSecond, oForm, oBrowse, oGrid, hEdit, hLabel, nCaller
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   oEmpty:cFileName := "empty.dbf"
   oEmpty:cAlias := "EMPTY"
   oEmpty:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open(), oEmpty:Open()
   oOther:GoTo(2)
   nCaller := Select()
   oTable:CreateIndex("work.ntx","KEY")
   oTable:SetOrder(1)
   oTable:GoTo(1)
   oSource := TDataSource():New(oTable)
   oSecond := TDataSource():New(oOther)
   DEFINE FORM oForm TITLE "B14D2B" SIZE 640, 340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,120 DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,120 DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Cat" OF oBrowse DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Cat" OF oGrid DATA "" WIDTH 90 ALIGN 0
   hLabel := UI_DBTextNew(oForm:hCpp, "", 10,150,100,24)
   hEdit := UI_DBEditNew(oForm:hCpp, "", 10,180,100,24)
   ? "FIELDS", HrGuiDbBind(hLabel,1,1), HrGuiDbBind(hEdit,2,2)
   ? "BIND", oSource:BindForm(oForm), oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid), Select()==nCaller
   ? "ORDER", oBrowse:RowCount(), AllTrim(HB_CStr(oBrowse:GetCell(0,0))), oBrowse:Selected(), oGrid:Selected(), oSource:RecNo()
   ? "CLAIM", oSecond:BindBrowse(oBrowse), oSecond:BindGrid(oGrid), oBrowse:LoadFromDataSource(oSecond), oGrid:LoadDbf(oOther)
   ? "FIRST", oSource:MoveFirst(), oSource:RecNo(), oBrowse:Selected(), oGrid:Selected(), AllTrim(HB_CStr(UI_GetProp(hLabel,"cText")))
   // Programmatic selection followed by same handler the native OnChange calls.
   oGrid:Select(2)
   ? "SELECT", oSource:AcceptGridSelection(), oSource:RecNo(), oBrowse:Selected(), AllTrim(HB_CStr(UI_GetProp(hLabel,"cText"))), Select()==nCaller
   UI_SetProp(hEdit,"cText","EDIT")
   oBrowse:Select(0)
   ? "DIRTY", oSource:AcceptBrowseSelection(), oSource:RecNo(), oBrowse:Selected(), oGrid:Selected(), AllTrim(HB_CStr(UI_GetProp(hEdit,"cText")))
   ? "VIEW_RELOAD", oSource:RefreshViews(), AllTrim(HB_CStr(UI_GetProp(hEdit,"cText")))
   ? "SAVE", oSource:SaveControls(), AllTrim(HB_CStr(oBrowse:GetCell(2,1))), AllTrim(HB_CStr(oGrid:GetCell(2,1))), oBrowse:Selected(), Select()==nCaller
   ? "EOF", oSource:MoveLast(), oSource:MoveNext(), oSource:Eof(), oBrowse:Selected(), oGrid:Selected()
   ? "FIRST_AGAIN", oSource:MoveFirst(), oBrowse:Selected(), oGrid:Selected()
   ? "REBIND", oSource:Bind(oOther), oBrowse:RowCount(), oBrowse:Selected(), AllTrim(HB_CStr(oGrid:GetCell(1,0))), Select()==nCaller
   ? "EMPTY", oSource:Bind(oEmpty), oBrowse:RowCount(), oGrid:RowCount(), oBrowse:Selected(), oGrid:Selected()
   ? "BACK", oSource:Bind(oTable), oBrowse:RowCount(), oBrowse:Selected(), oGrid:Selected()
   ? "DETACH", oSource:UnbindBrowse(), oSecond:BindBrowse(oBrowse), oSecond:UnbindBrowse(), oSource:BindBrowse(oBrowse)
   oForm:Destroy()
   ? "DEAD", oSource:RefreshViews(), oSource:UnbindBrowse(), oSource:UnbindGrid(), oSource:UnbindForm(), oSource:MoveNext(), Select()==nCaller
   oSource:Unbind()
   oTable:Close()
   oOther:Close()
   oEmpty:Close()
RETURN NIL
