#include "dbinfo.ch"
#include "rddsys.ch"
REQUEST DBFNTX, DBFCDX
FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "meta.dbf", "META", .T., .F.)
   Inspect()
   dbUseArea(.T., "DBFCDX", "other.dbf", "OTHER", .F., .T.)
   ? RddName(), DbInfo(DBI_ISREADONLY), DbInfo(DBI_SHARED)
   dbCloseAll()
RETURN NIL

FUNCTION Inspect()
   LOCAL a := DbStruct()
   LOCAL drivers := RddList(RDT_FULL)
   LOCAL i := 1
   LOCAL hasNtx := .F.
   LOCAL hasCdx := .F.
   ? Len(a), Len(DbStruct()), ValType(DbStruct())
   ? a[1][1], a[1][2], a[1][3], a[1][4]
   ? a[2][1], a[2][2], a[2][3], a[2][4]
   ? a[3][1], a[3][2], a[3][3], a[3][4]
   ? RddName(), DbInfo(DBI_ISDBF), DbInfo(DBI_GETHEADERSIZE), DbInfo(DBI_GETRECSIZE)
   ? DbInfo(DBI_ALIAS), DbInfo(DBI_FCOUNT), DbInfo(DBI_SHARED), DbInfo(DBI_ISREADONLY)
   ? ValType(DbInfo(DBI_LASTUPDATE)), Len(DbFilter()), DbInfo(DBI_LOCKCOUNT)
   ? dbRLock(1), DbInfo(DBI_LOCKCOUNT)
   dbRUnlock(1)
   ? DbInfo(DBI_LOCKCOUNT)
   ? ValType(RddList()), ValType(drivers), Len(RddList(RDT_FULL)) > 0
   FOR i := 1 TO Len(drivers)
      IF drivers[i] == "DBFNTX"
         hasNtx := .T.
      ENDIF
      IF drivers[i] == "DBFCDX"
         hasCdx := .T.
      ENDIF
   NEXT
   ? hasNtx, hasCdx
   dbCloseArea()
   ? a[1][1], a[2][3]
RETURN NIL
