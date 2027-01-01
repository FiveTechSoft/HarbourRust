FUNCTION Main()
    LOCAL oAdo
    oAdo := CreateObject("ADODB.Connection")
    ? "CREATE_ERROR", COMERROR()
    ? "ADO_VERSION", oAdo:Version
    ? "VERSION_ERROR", COMERROR()
    oAdo:ConnectionTimeout := 5
    ? "SET_ERROR", COMERROR()
    ? "ADO_TIMEOUT", oAdo:ConnectionTimeout
    ? "GET_ERROR", COMERROR()
    ? "ADO_STATE", oAdo:State
    ? "STATE_ERROR", COMERROR()
    COMRELEASE(oAdo)
    ? "RELEASE_ERROR", COMERROR()
    COMRELEASEALL()
RETURN NIL
