// B14D1: noninteractive Win64 GUI gate. Synthetic DBFs only.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oShared := TDBFTable():New()
   LOCAL oAlt := TDBFTable():New()
   LOCAL oSource, oForm, oBlank, hLabel, hEdit, hCombo, hCheck, nCaller, n
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   oShared:cFileName := "shared.dbf"
   oShared:cAlias := "SHARED"
   oShared:cRDD := "DBFNTX"
   oShared:lReadOnly := .F.
   oShared:lShared := .T.
   oAlt:cFileName := "alt.dbf"
   oAlt:cAlias := "ALT"
   oAlt:cRDD := "DBFNTX"
   oAlt:lReadOnly := .F.
   ? "OPEN", oTable:Open(), oShared:Open(), oAlt:Open(), oOther:Open()
   oOther:GoTo(2)
   nCaller := Select()
   oTable:GoTo(1)
   oSource := TDataSource():New(oTable)
   DEFINE FORM oForm TITLE "B14D1" SIZE 400,240
   DEFINE FORM oBlank TITLE "No bound controls" SIZE 200,100
   hLabel := UI_DBTextNew(oForm:hCpp, "", 10,10,100,24)
   hEdit := UI_DBEditNew(oForm:hCpp, "", 10,40,100,24)
   hCombo := UI_DBComboBoxNew(oForm:hCpp, 10,70,140,100)
   hCheck := UI_DBCheckBoxNew(oForm:hCpp, "Activo", 10,110,120,24)
   ? "BIND", HrGuiDbBind(hLabel, 1, 1), HrGuiDbBind(hEdit, 1, 2), HrGuiDbBind(hCombo, 2, 3), HrGuiDbBind(hCheck, 3, 4)
   ? "NO_REFRESH", oForm:SaveToDB(oSource), Select()==nCaller
   ? "REFRESH", oForm:RefreshFromDB(oSource)
   UI_SetProp(hLabel, "cText", "ZZ")
   UI_SetProp(hEdit, "cText", "AA")
   UI_SetProp(hCombo, "cText", "NEW")
   UI_SetProp(hCheck, "lChecked", .F.)
   n := oForm:SaveToDB(oSource)
   ? "SAVE", n, AllTrim(HB_CStr(oSource:FieldGet(1))), AllTrim(HB_CStr(oSource:FieldGet(2))), oSource:FieldGet(3), oSource:FieldGet(4), Select()==nCaller
   ? "SINGLE_USE", oForm:SaveToDB(oSource)
   oForm:RefreshFromDB(oSource)
   UI_SetProp(hEdit, "cText", "XX")
   UI_SetProp(hCombo, "cText", "TOOLONG")
   n := oForm:SaveToDB(oSource)
   ? "WIDTH", n, AllTrim(HB_CStr(oSource:FieldGet(1))), AllTrim(HB_CStr(oSource:FieldGet(2))), Select()==nCaller
   // Two writable controls on one field are rejected before the first put.
   HrGuiDbBind(hCombo, 1, 3)
   oForm:RefreshFromDB(oSource)
   UI_SetProp(hEdit, "cText", "BB")
   UI_SetProp(hCombo, "cText", "CC")
   ? "DUPLICATE", oForm:SaveToDB(oSource), AllTrim(HB_CStr(oSource:FieldGet(1)))
   HrGuiDbBind(hCombo, 2, 3)
   oForm:RefreshFromDB(oSource)
   HrGuiDbBind(hCheck, 4, 4)
   UI_SetProp(hEdit, "cText", "BB")
   ? "BAD_BIND", oForm:SaveToDB(oSource), AllTrim(HB_CStr(oSource:FieldGet(1)))
   HrGuiDbBind(hCheck, 3, 4)
   oForm:RefreshFromDB(oSource)
   oSource:MoveNext()
   ? "STALE_REC", oForm:SaveToDB(oSource), oSource:RecNo(), AllTrim(HB_CStr(oSource:FieldGet(1))), Select()==nCaller
   oSource:MoveFirst()
   oForm:RefreshFromDB(oSource)
   oSource:FieldPut(2, "DIFF")
   ? "STALE_VALUE", oForm:SaveToDB(oSource), AllTrim(HB_CStr(oSource:FieldGet(2)))
   oSource:FieldPut(2, "NEW")
   oSource:Save()
   oForm:RefreshFromDB(oSource)
   oSource:Bind(oAlt)
   ? "WRONG_SOURCE", oForm:SaveToDB(oSource), AllTrim(HB_CStr(oSource:FieldGet(1))), Select()==nCaller
   oSource:Bind(oTable)
   oForm:RefreshFromDB(oSource)
   oSource:Bind(oShared)
   ? "SHARED", oForm:SaveToDB(oSource), Select()==nCaller
   oForm:RefreshFromDB(oSource)
   ? "SHARED_REFRESH", oForm:SaveToDB(oSource)
   oSource:Bind(oOther)
   oForm:RefreshFromDB(oSource)
   ? "READONLY", oForm:SaveToDB(oSource), Select()==nCaller
   oSource:Bind(oTable)
   oForm:RefreshFromDB(oSource)
   oSource:Unbind()
   ? "UNBOUND", oForm:SaveToDB(oSource)
   oSource:Bind(oTable)
   ? "EMPTY_FORM_REFRESH", oBlank:RefreshFromDB(oSource)
   ? "EMPTY_FORM_SAVE", oBlank:SaveToDB(oSource)
   oSource:MoveLast()
   oSource:MoveNext()
   oForm:RefreshFromDB(oSource)
   ? "EOF", oForm:SaveToDB(oSource), oSource:Eof(), Select()==nCaller
   oSource:MoveFirst()
   oForm:RefreshFromDB(oSource)
   oForm:Destroy()
   ? "DESTROYED", oForm:SaveToDB(oSource), Select()==nCaller
   oBlank:Destroy()
   oTable:Close()
   oShared:Close()
   oAlt:Close()
   oOther:Close()
RETURN NIL
