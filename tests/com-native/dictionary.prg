FUNCTION Main()
    LOCAL o, a
    o := CreateObject("Scripting.Dictionary")
    ? "CREATE_ERROR", COMERROR()
    a := o
    a:Add("hello", 42)
    ? "ADD_ERROR", COMERROR()
    ? "COUNT", o:Count
    ? "COUNT_ERROR", COMERROR()
    ? "ITEM", o:Item("hello")
    ? "ITEM_ERROR", COMERROR()
    ? "EXISTS", o:Exists("hello")
    ? "EXISTS_ERROR", COMERROR()
    o:RemoveAll()
    ? "REMOVE_ERROR", COMERROR()
    ? "COUNT_AFTER", o:Count
    ? "AFTER_ERROR", COMERROR()
    COMRELEASE(a)
    ? "RELEASE_ERROR", COMERROR()
    ? "STALE_HANDLE", o:Count
    ? "EXPECTED_ERROR", COMERROR()
    COMRELEASEALL()
RETURN NIL
