// Public common API, independent index bags produced by the native test.
REQUEST DBFNTX
FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .T.)
   dbSetIndex("alpha.ntx")
   dbSetIndex("amount.ntx")
   dbSetIndex("dates.ntx")
   dbSetOrder(1)
   GO TOP
   ? "CHAR", IndexOrd(), OrdKey(), Len(OrdFor()), OrdIsUnique(), OrdDescend(), OrdKeyVal(), RecNo()
   dbSetOrder(2)
   GO TOP
   ? "NUM", IndexOrd(), OrdKey(), ValType(OrdKeyVal()), OrdKeyVal(), RecNo()
   dbSetOrder(3)
   GO TOP
   ? "DATE", IndexOrd(), OrdKey(), ValType(OrdKeyVal()), DToS(OrdKeyVal()), RecNo()
   dbCloseAll()
RETURN NIL
