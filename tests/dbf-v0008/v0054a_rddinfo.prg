#include "dbinfo.ch"
FUNCTION Main()
   LOCAL cDriver := "dbfcdx"
   LOCAL nSelector := RDDI_ORDBAGEXT
   LOCAL cSaved := Dbf()
   ? "EMPTY", Len(cSaved), Len(DbDriver()), RddInfo(RDDI_ISDBF), RddInfo(RDDI_TABLEEXT), RddInfo(nSelector)
   dbUseArea(.T.,"DBFNTX","first.dbf","FIRST",.F.,.T.)
   dbGoTo(2)
   cSaved := Dbf()
   ? "FIRST", Dbf(), DbDriver(), RddName(), Select(), RecNo()
   ? "EXPLICIT", RddInfo(nSelector,NIL,cDriver), RddInfo(nSelector,NIL,"dbfntx"), RddInfo(RDDI_LOCAL), RddInfo(RDDI_REMOTE), RddInfo(RDDI_LARGEFILE)
   ? "CHANGE", RddSetDefault("DBFCDX"), RddInfo(nSelector), DbDriver(), Select(), RecNo()
   dbUseArea(.T.,NIL,"second.dbf","SECOND",.F.,.T.)
   ? "SECOND", Dbf(), DbDriver(), Select(), RecNo()
   dbSelectArea(1)
   ? "BACK", Dbf(), DbDriver(), Select(), RecNo(), cSaved
   dbCloseAll()
   ? "CLOSED", Len(Dbf()), Len(DbDriver()), RddInfo(nSelector), cSaved
RETURN NIL
