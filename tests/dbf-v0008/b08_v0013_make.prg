REQUEST DBFNTX
REQUEST DBFCDX
FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "numeric.dbf", "NUMERIC", .F., .F.)
   INDEX ON AMOUNT TO "numeric.ntx"
   ? dbSeek(-3.25), RecNo()
   dbCloseArea()
   dbUseArea(.T., "DBFCDX", "desc.dbf", "CDXDATA", .F., .F.)
   INDEX ON NAME TAG DOWN DESCENDING
   ? RecNo()
   dbCloseArea()
RETURN NIL
