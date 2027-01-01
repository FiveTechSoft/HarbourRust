// Cross-read the native production bag; no manual OrdListAdd necessary.
FUNCTION Main()
   dbUseArea(.T., "DBFCDX", "prod.dbf", "STREAD", .F., .T.)
   dbSetOrder(1)
   dbGoTop()
   ? RecNo()
   ? dbSeek("32.00")
   ? RecNo()
   ? dbSeek("05.00")
   ? RecNo()
   ? RecCount()
   dbCloseArea()
RETURN NIL
