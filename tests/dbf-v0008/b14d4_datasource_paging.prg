// Native GUI gate with synthetic 12,345-record table and reverse physical keys.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oEmpty := TDBFTable():New()
   LOCAL oSource, oForm, oBrowse, oGrid, hEdit, nCaller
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
   SET DELETED OFF
   ? "OPEN", oTable:Open(), oOther:Open(), oEmpty:Open()
   oOther:GoTo(1)
   nCaller := Select()
   oTable:GoTop()
   oSource := TDataSource():New(oTable)
   DEFINE FORM oForm TITLE "B14D4" SIZE 640,340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,120 DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,120 DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 90 ALIGN 0
   ? "BIND", oSource:SetPageSize(128), oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid)
   ? "NATURAL", oSource:VisibleCount(), oSource:PageCount(), oSource:PageNo(), oBrowse:RowCount(), oGrid:RowCount(), AllTrim(HB_CStr(oBrowse:GetCell(0,0))), AllTrim(HB_CStr(oGrid:GetCell(127,0))), Select()==nCaller
   ? "TAIL", oSource:GoToPage(97), oSource:PageNo(), oSource:RecNo(), oBrowse:RowCount(), oGrid:RowCount(), AllTrim(HB_CStr(oBrowse:GetCell(0,0)))
   ? "LAST", oSource:MoveLast(), oSource:RecNo(), oBrowse:Selected(), oGrid:Selected()
   ? "EOF", oSource:MoveNext(), oSource:Eof(), oBrowse:Selected(), oGrid:Selected()
   ? "BACK", oSource:MovePrev(), oSource:RecNo(), oBrowse:Selected(), Select()==nCaller
   ? "LIMITS", oSource:GoToPage(0), oSource:GoToPage(98), oSource:SetPageSize(0), oSource:SetPageSize(1001), oSource:PageSize()
   ? "GOTO", oSource:GoTo(10240), oSource:PageNo(), oBrowse:Selected(), oGrid:Selected()
   ? "CROSS", oSource:MoveNext(), oSource:RecNo(), oSource:PageNo(), oBrowse:Selected(), oGrid:Selected()
   ? "PAGES", oSource:PagePrev(), oSource:RecNo(), oSource:PageNo(), oSource:PageNext(), oSource:RecNo(), oSource:PageNo()
   // Change order/scope through the owner; explicit reload is required.
   oTable:CreateIndex("work.ntx","KEY")
   oTable:SetOrder(1)
   oTable:GoTop()
   ? "ORDER", oSource:RefreshViews(), oSource:RecNo(), oBrowse:Selected(), AllTrim(HB_CStr(oGrid:GetCell(0,0))), AllTrim(HB_CStr(oGrid:GetCell(127,0)))
   ? "ORDERPAGE", oSource:GoToPage(81), oSource:RecNo(), oSource:PageNo(), AllTrim(HB_CStr(oBrowse:GetCell(0,0))), AllTrim(HB_CStr(oGrid:GetCell(127,0)))
   oTable:SetScope(0,"010100")
   oTable:SetScope(1,"010360")
   SET DELETED ON
   oTable:GoTop()
   ? "SCOPE", oSource:RefreshViews(), oSource:VisibleCount(), oSource:PageCount(), oSource:PageNo(), AllTrim(HB_CStr(oBrowse:GetCell(0,0))), AllTrim(HB_CStr(oBrowse:GetCell(127,0)))
   ? "SCOPETAIL", oSource:GoToPage(3), oSource:RecNo(), oSource:PageNo(), oBrowse:RowCount(), AllTrim(HB_CStr(oGrid:GetCell(0,0)))
   oGrid:Select(2)
   ? "SELECT", oSource:AcceptGridSelection(), oSource:RecNo(), oBrowse:Selected(), oGrid:Selected(), Select()==nCaller
   hEdit := UI_DBEditNew(oForm:hCpp, "", 10,180,100,24)
   ? "FORM", HrGuiDbBind(hEdit,1,2), oSource:BindForm(oForm)
   UI_SetProp(hEdit,"cText","EDITED")
   ? "DIRTY", oSource:GoToPage(1), oSource:RecNo(), oSource:PageNo(), AllTrim(HB_CStr(UI_GetProp(hEdit,"cText")))
   ? "CLEAN", oSource:RefreshControls(), oSource:GoToPage(1), oSource:RecNo(), oSource:PageNo()
   ? "UNFORM", oSource:UnbindForm()
   SET DELETED OFF
   ? "EMPTY", oSource:Bind(oEmpty), oSource:PageCount(), oSource:PageNo(), oBrowse:RowCount(), oGrid:RowCount(), oSource:GoToPage(1)
   ? "UNBIND", oSource:UnbindBrowse(), oSource:UnbindGrid(), oSource:PageNo(), Select()==nCaller
   oForm:Destroy()
   oSource:Unbind()
   oTable:Close()
   oOther:Close()
   oEmpty:Close()
RETURN NIL
