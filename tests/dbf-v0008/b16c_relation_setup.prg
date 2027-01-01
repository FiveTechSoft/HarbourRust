FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "child_ntx.dbf", "CHILD", .F., .F.)
   INDEX ON KEY TO "child.ntx"
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "child_cdx.dbf", "CHILD", .F., .F.)
   INDEX ON KEY TAG CHILD
   dbCloseAll()
RETURN NIL
