#include "dbinfo.ch"
FUNCTION Main()
   LOCAL cFilter := "ACTIVE"
   LOCAL cSaved := ""
   dbUseArea(.T., "DBFNTX", "meta.dbf", "META", .F., .F.)
   dbSetFilter(cFilter)
   cSaved := DbFilter()
   cFilter := "OTHER"
   ? DbFilter(), DbInfo(DBI_DBFILTER)
   dbSetFilter({|| RecNo() > 0}, "RecNo() > 0")
   ? DbFilter()
   dbSetFilter({|| RecNo() > 0})
   ? Len(DbFilter())
   dbClearFilter()
   ? Len(DbFilter())
   dbCloseAll()
   ? cSaved
RETURN NIL
