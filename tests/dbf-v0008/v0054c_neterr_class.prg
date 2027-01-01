FUNCTION Main()
   LOCAL oFirst := TDBFTable():New()
   LOCAL oSecond := TDBFTable():New()
   oFirst:cFileName := "first.dbf"
   oFirst:cAlias := "FIRST"
   oFirst:cRDD := "DBFNTX"
   oSecond:cFileName := "third.dbf"
   oSecond:cAlias := "THIRD"
   oSecond:cRDD := "DBFCDX"
   ? "OPEN", oFirst:Open(), oSecond:Open()
   dbSelectArea(2)
   ? "CLASS", oFirst:Header(), oFirst:LUpdate()==StoD("20260103"), oSecond:LUpdate()==StoD(""), Select()
   ? "FLAG", oFirst:NetErr(.T.), oSecond:NetErr(), oSecond:NetErr(.F.), NetErr()
   oFirst:Close()
   ? "CLOSED", oFirst:Header(), oFirst:LUpdate()==StoD(""), Select()
   oSecond:Close()
RETURN NIL
