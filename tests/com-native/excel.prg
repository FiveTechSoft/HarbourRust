FUNCTION Main()
    LOCAL oExcel
    oExcel := CreateObject("Excel.Application")
    ? "CREATE_ERROR", COMERROR()
    ? "EXCEL_VERSION", oExcel:Version
    ? "VERSION_ERROR", COMERROR()
    oExcel:Visible := .F.
    ? "SET_ERROR", COMERROR()
    ? "EXCEL_VISIBLE", oExcel:Visible
    ? "GET_ERROR", COMERROR()
    oExcel:Quit()
    ? "QUIT_ERROR", COMERROR()
    COMRELEASE(oExcel)
    ? "RELEASE_ERROR", COMERROR()
    COMRELEASEALL()
RETURN NIL
