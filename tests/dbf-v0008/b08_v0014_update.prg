REQUEST DBFCDX
FUNCTION Main()
   dbUseArea(.T., "DBFCDX", "filter.dbf", "DATA", .F., .F.)
   OrdSetFocus("LIVE")
   dbGoto(1)
   FieldPut(2, .T.)
   ? dbSeek("A"), RecNo()
   dbGoto(2)
   FieldPut(2, .F.)
   ? dbSeek("B"), RecNo()
   dbCommit()
   dbCloseArea()
RETURN NIL
