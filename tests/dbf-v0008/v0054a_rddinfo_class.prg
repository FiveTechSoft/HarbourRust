#include "dbinfo.ch"
FUNCTION Main()
   LOCAL oFirst := TDBFTable():New()
   LOCAL oSecond := TDBFTable():New()
   oFirst:cFileName := "first.dbf"
   oFirst:cAlias := "FIRST"
   oFirst:cRDD := "DBFNTX"
   oSecond:cFileName := "second.dbf"
   oSecond:cAlias := "SECOND"
   oSecond:cRDD := "DBFCDX"
   ? "OPEN", oFirst:Open(), oSecond:Open()
   oFirst:GoTo(2)
   dbSelectArea(2)
   ? "CLASS", oFirst:Dbf(), oFirst:DbDriver(), oFirst:RddInfo(RDDI_ORDBAGEXT), Select(), oFirst:RecNo()
   ? "SECOND", oSecond:Dbf(), oSecond:DbDriver(), oSecond:RddInfo(RDDI_ORDBAGEXT), Select()
   oFirst:Close()
   ? "CLOSED", Len(HB_CStr(oFirst:Dbf())), Len(HB_CStr(oFirst:DbDriver())), oFirst:RddInfo(RDDI_ORDBAGEXT) == NIL, Select()
   oSecond:Close()
RETURN NIL
