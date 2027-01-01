#include "dbinfo.ch"
FUNCTION Main()
   LOCAL cPrevious := RddSetDefault()
   LOCAL cDriver := "dbfntx"
   LOCAL cEmpty := ""
   LOCAL cAlias := "DYNAMIC"
   ? "INITIAL", cPrevious, DbSetDriver()
   USE "first.dbf" ALIAS FIRST NEW READONLY
   ? "FIRST", RddName(), Alias(), RecNo()
   ? "SET", RddSetDefault("dbfcdx"), RddSetDefault(NIL), RddName(), cPrevious
   USE "second.dbf" NEW READONLY
   ? "SECOND", RddName(), Alias(), Select(), DbInfo(DBI_ISREADONLY)
   USE "third.dbf" VIA "dbfntx" NEW READONLY
   ? "THIRD", RddName(), Alias(), Select(), RddSetDefault()
   dbUseArea(.T., cDriver, "fourth.dbf", cAlias, .F., .T.)
   ? "DYNAMIC", RddName(), Alias(), Select(), RddSetDefault()
   dbCloseAll()
   dbUseArea(.T., NIL, "first.dbf", NIL, .T., .T.)
   ? "OMITTED", RddName(), Alias(), DbInfo(DBI_SHARED), DbInfo(DBI_ISREADONLY)
   dbCloseAll()
   dbUseArea(NIL, , "first.dbf")
   ? "SHORT", RddName(), Alias(), DbInfo(DBI_SHARED), DbInfo(DBI_ISREADONLY)
   dbCloseAll()
   ? "RESTORE", DbSetDriver(cDriver), RddSetDefault(), RddSetDefault("NO_DRIVER"), RddSetDefault(cEmpty)
   dbUseArea(.T., cEmpty, "first.dbf", cEmpty, .F., .T.)
   ? "EMPTY", RddName(), Alias(), Select()
   dbCloseAll()
   ? "CLOSED", RddSetDefault(), Used(), cPrevious
RETURN NIL
