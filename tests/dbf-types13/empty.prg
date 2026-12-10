PROCEDURE CheckCompactMemoAtEof()
LOCAL cMemoTable := "sub.v1/newtab.custom"
dbUseArea(.T., "DBFNTX", cMemoTable, "EX", .F., .T.)
? FCount(), RecCount(), Eof(), ValType(MEM), FieldGet(3) + "|"
? ValType(CHANGED), Empty(CHANGED)
dbCloseArea()
RETURN NIL
