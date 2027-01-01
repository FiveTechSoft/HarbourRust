FUNCTION Main()
    LOCAL o := CreateObject("HarbourRust.NoSuchProgId.999")
    ? "MISSING", o
    ? "EXPECTED_ERROR", COMERROR()
    COMRELEASEALL()
RETURN NIL
