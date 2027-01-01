// Noninteractive Windows gate: registered form controls borrow a live source.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oForm, oOtherForm, oEmptyForm, oSource, nCaller
   LOCAL hText, hEdit, hCombo, hCheck, hOtherText
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oEmpty := TDBFTable():New()
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   oEmpty:cFileName := "empty.dbf"
   oEmpty:cAlias := "EMPTY"
   oEmpty:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oEmpty:Open(), oOther:Open()
   oTable:GoTo(2)
   oOther:GoTo(2)
   nCaller := Select()
   oSource := TDataSource():New(oTable)
   DEFINE FORM oForm TITLE "B14C2" SIZE 400, 240
   DEFINE FORM oOtherForm TITLE "Unrelated" SIZE 300, 200
   DEFINE FORM oEmptyForm TITLE "No bindings" SIZE 300, 200
   hText := UI_DBTextNew(oForm:hCpp, "", 10, 10, 150, 24)
   hEdit := UI_DBEditNew(oForm:hCpp, "", 10, 40, 150, 26)
   hCombo := UI_DBComboBoxNew(oForm:hCpp, 10, 70, 150, 100)
   hCheck := UI_DBCheckBoxNew(oForm:hCpp, "Activo", 10, 100, 150, 26)
   hOtherText := UI_DBTextNew(oOtherForm:hCpp, "otro", 10, 10, 150, 24)
   ? "BIND", HrGuiDbBind(hText, 1, 1), HrGuiDbBind(hEdit, 1, 2), HrGuiDbBind(hCombo, 1, 3), HrGuiDbBind(hCheck, 3, 4), HrGuiDbBind(hOtherText, 1, 1)
   ? "FIRST", oForm:RefreshFromDB(oSource), AllTrim(HB_CStr(UI_GetProp(hText,"cText"))), AllTrim(HB_CStr(UI_GetProp(hEdit,"cText"))), AllTrim(HB_CStr(UI_GetProp(hCombo,"cText"))), UI_GetProp(hCheck,"lChecked"), oTable:RecNo(), Select()==nCaller
   ? "ISOLATE", UI_GetProp(hOtherText,"cText"), oOther:RecNo(), oEmptyForm:RefreshFromDB(oSource), Select()==nCaller
   oSource:MoveNext()
   ? "NEXT", oForm:RefreshFromDB(oSource), AllTrim(HB_CStr(UI_GetProp(hText,"cText"))), UI_GetProp(hCheck,"lChecked"), oTable:RecNo(), Select()==nCaller
   // A bad later binding cannot change an earlier control.
   HrGuiDbBind(hCheck, 2, 4)
   oSource:MoveFirst()
   ? "BAD_TYPE", oForm:RefreshFromDB(oSource), AllTrim(HB_CStr(UI_GetProp(hText,"cText"))), Select()==nCaller
   HrGuiDbBind(hCheck, 4, 4)
   ? "BAD_FIELD", oForm:RefreshFromDB(oSource), AllTrim(HB_CStr(UI_GetProp(hText,"cText"))), Select()==nCaller
   HrGuiDbBind(hCheck, 3, 4)
   oSource:MoveLast()
   oSource:MoveNext()
   ? "EOF", oForm:RefreshFromDB(oSource), Len(HB_CStr(UI_GetProp(hText,"cText"))), Len(HB_CStr(UI_GetProp(hEdit,"cText"))), Len(HB_CStr(UI_GetProp(hCombo,"cText"))), UI_GetProp(hCheck,"lChecked"), oTable:Eof(), Select()==nCaller
   HrGuiDbBind(hCheck, 2, 4)
   ? "BAD_EOF", oForm:RefreshFromDB(oSource), Select()==nCaller
   HrGuiDbBind(hCheck, 3, 4)
   oSource:Bind(oOther)
   ? "REBIND", oForm:RefreshFromDB(oSource), AllTrim(HB_CStr(UI_GetProp(hText,"cText"))), Select()==nCaller
   oSource:Bind(oEmpty)
   ? "EMPTY", oForm:RefreshFromDB(oSource), Len(HB_CStr(UI_GetProp(hText,"cText"))), oEmpty:Eof(), Select()==nCaller
   oSource:Bind(oOther)
   oForm:RefreshFromDB(oSource)
   oOther:Close()
   ? "CLOSED", oForm:RefreshFromDB(oSource), AllTrim(HB_CStr(UI_GetProp(hText,"cText")))
   oSource:Bind(oTable)
   oSource:Unbind()
   ? "UNBOUND", oForm:RefreshFromDB(oSource), AllTrim(HB_CStr(UI_GetProp(hText,"cText")))
   oSource:Bind(oTable)
   oEmptyForm:Destroy()
   ? "DESTROYED", oEmptyForm:RefreshFromDB(oSource)
   oTable:Close()
   oEmpty:Close()
   oOtherForm:Destroy()
   oForm:Destroy()
RETURN NIL
