// Noninteractive Win64 GUI test with synthetic tables.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource, oSecond, oForm, hLabel, hEdit, hCombo, hCheck, nCaller, n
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
   oTable:GoTo(1)
   oSource := TDataSource():New(oTable)
   oSecond := TDataSource():New(oOther)
   DEFINE FORM oForm TITLE "B14D2A" SIZE 400,240
   hLabel := UI_DBTextNew(oForm:hCpp, "", 10,10,100,24)
   hEdit := UI_DBEditNew(oForm:hCpp, "", 10,40,100,24)
   hCombo := UI_DBComboBoxNew(oForm:hCpp, 10,70,140,100)
   hCheck := UI_DBCheckBoxNew(oForm:hCpp, "Activo", 10,110,120,24)
   ? "BIND", HrGuiDbBind(hLabel, 1, 1), HrGuiDbBind(hEdit, 1, 2), HrGuiDbBind(hCombo, 2, 3), HrGuiDbBind(hCheck, 3, 4)
   ? "CONNECT", oSource:BindForm(oForm), AllTrim(HB_CStr(UI_GetProp(hEdit, "cText"))), Select()==nCaller
   ? "CLAIM", oSecond:BindForm(oForm), oForm:RefreshFromDB(oSecond), oForm:SaveToDB(oSecond)
   ? "NEXT", oSource:MoveNext(), oSource:RecNo(), AllTrim(HB_CStr(UI_GetProp(hLabel, "cText"))), AllTrim(HB_CStr(UI_GetProp(hCombo, "cText"))), UI_GetProp(hCheck, "lChecked"), Select()==nCaller
   ? "PREV", oSource:MovePrev(), oSource:RecNo(), AllTrim(HB_CStr(UI_GetProp(hEdit, "cText"))), UI_GetProp(hCheck, "lChecked")
   UI_SetProp(hEdit, "cText", "AA")
   UI_SetProp(hCombo, "cText", "NEW")
   UI_SetProp(hCheck, "lChecked", .F.)
   ? "DIRTY", oSource:MoveNext(), oSource:Bind(oOther), oSource:RecNo(), AllTrim(HB_CStr(UI_GetProp(hEdit, "cText"))), Select()==nCaller
   n := oSource:SaveControls()
   ? "SAVE", n, AllTrim(HB_CStr(oSource:FieldGet(1))), AllTrim(HB_CStr(UI_GetProp(hLabel, "cText"))), AllTrim(HB_CStr(oSource:FieldGet(2))), oSource:FieldGet(3), Select()==nCaller
   UI_SetProp(hEdit, "cText", "XX")
   ? "DISCARD", oSource:RefreshControls(), AllTrim(HB_CStr(UI_GetProp(hEdit, "cText")))
   UI_SetProp(hCombo, "cText", "TOOLONG")
   ? "INVALID", oSource:SaveControls(), oSource:MoveNext(), AllTrim(HB_CStr(oSource:FieldGet(2)))
   ? "RELOAD", oSource:RefreshControls(), oSource:MoveLast(), oSource:RecNo()
   ? "EOF", oSource:MoveNext(), oSource:Eof(), Len(HB_CStr(UI_GetProp(hEdit, "cText"))), UI_GetProp(hCheck, "lChecked"), Select()==nCaller
   ? "FIRST", oSource:MoveFirst(), oSource:RecNo(), AllTrim(HB_CStr(UI_GetProp(hEdit, "cText")))
   ? "REBIND", oSource:Bind(oOther), AllTrim(HB_CStr(UI_GetProp(hEdit, "cText"))), Select()==nCaller
   ? "READONLY", oSource:SaveControls(), oSource:RefreshControls()
   ? "BACK", oSource:Bind(oTable), AllTrim(HB_CStr(UI_GetProp(hEdit, "cText")))
   ? "DETACH", oSource:UnbindForm(), oSecond:BindForm(oForm), oSecond:UnbindForm(), oSource:BindForm(oForm)
   oForm:Destroy()
   ? "DEAD", oSource:MoveNext(), oSource:UnbindForm(), oSource:MoveNext(), oSource:RecNo(), Select()==nCaller
   oTable:Close()
   oOther:Close()
RETURN NIL
