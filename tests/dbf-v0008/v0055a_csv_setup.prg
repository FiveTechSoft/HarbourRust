FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   INDEX ON KEY TO "view.ntx"
   INDEX ON KEY TO "desc.ntx" DESCENDING
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "cdx.dbf", "CDX", .F., .F.)
   INDEX ON KEY TAG ALPHA
   dbCloseAll()
RETURN NIL
