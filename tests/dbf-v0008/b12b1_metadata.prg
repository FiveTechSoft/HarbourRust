#include "dbinfo.ch"
REQUEST DBFNTX
FUNCTION Main()
   LOCAL cSaved := ""
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   ? Upper(OrdBagExt()), OrdCount()
   dbCreateIndex("main.ntx", "KEY")
   cSaved := IndexKey()
   ? Upper(OrdBagName()), Upper(OrdBagName(1)), Upper(OrdBagName("MAIN"))
   ? OrdCount(), IndexKey(1), cSaved
   ? dbOrderInfo(DBOI_EXPRESSION), dbOrderInfo(DBOI_NAME), dbOrderInfo(DBOI_NUMBER)
   ? dbOrderInfo(DBOI_ISCOND), dbOrderInfo(DBOI_ISDESC), dbOrderInfo(DBOI_UNIQUE)
   ? dbOrderInfo(DBOI_KEYTYPE), dbOrderInfo(DBOI_KEYSIZE), dbOrderInfo(DBOI_ORDERCOUNT)
   OrdScope(0, "B")
   OrdScope(1, "D")
   GO TOP
   ? dbOrderInfo(DBOI_KEYCOUNT), dbOrderInfo(DBOI_POSITION), RecNo()
   ? dbOrderInfo(DBOI_SCOPETOP), dbOrderInfo(DBOI_SCOPEBOTTOM)
   dbCloseAll()
   ? cSaved
RETURN NIL
