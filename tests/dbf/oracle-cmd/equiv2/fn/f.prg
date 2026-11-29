FUNCTION Main()


   dbUseArea(.F., "DBFNTX", "people.dbf", "PEOPLE", .F., .F.)
   ? people->qty, name
   people->qty := 5
   dbCloseArea()
RETURN NIL
