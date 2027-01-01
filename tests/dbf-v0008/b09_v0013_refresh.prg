FUNCTION Main()
   dbUseArea(.T., "DBFCDX", "plain.dbf", "PLAIN", .T., .T.)
   ? dbRefresh(), RecCount()
   dbSkip(0)
   dbCloseArea()
   ? dbRefresh()
RETURN NIL
