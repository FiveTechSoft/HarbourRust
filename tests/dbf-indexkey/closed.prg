PROCEDURE ProbeClosedAreaIndexKey()
   dbUseArea(.T., "DBFNTX", "names.dbf", "NAMES", .F., .T.)
   dbCloseArea()
   OutStd(ValType(IndexKey()))
RETURN
