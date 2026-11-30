FUNCTION Main()
   FIELD qty IN people
   FIELD name
   dbUseArea(.F., "DBFNTX", "people.dbf", "PEOPLE", .F., .F.)
   ? qty, name
   qty := 5
   dbCloseArea()
RETURN NIL
