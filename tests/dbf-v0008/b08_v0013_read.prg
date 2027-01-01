REQUEST DBFNTX
REQUEST DBFCDX
FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "numeric.dbf", "NUMERIC", .F., .T.)
   OrdListAdd("numeric.ntx")
   dbGoTop()
   ? RecNo()
   ? dbSeek(-3.25), RecNo()
   ? dbSeek(12.50), RecNo()
   dbCloseArea()
   dbUseArea(.T., "DBFCDX", "desc.dbf", "CDXDATA", .F., .T.)
   OrdSetFocus("DOWN")
   dbGoTop()
   ? RecNo()
   dbSkip(1)
   ? RecNo()
   dbCloseArea()
RETURN NIL
