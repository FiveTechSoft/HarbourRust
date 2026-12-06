FUNCTION Main()
   dbUseArea(.F., "DBFNTX", "people.dbf", "PEOPLE", .F., .F.)
   dbUseArea(.F., "DBFNTX", "empty.dbf", "EE", .F., .T.)
   dbUseArea(.T., "DBFNTX", "people.dbf", "Z1", .T., .T.)
   dbUseArea(.T., "DBFNTX", "people.dbf", "PA", .F., .F.)
   pa->(dbCloseArea())
   dbCloseArea()
   dbCloseArea()
RETURN NIL
