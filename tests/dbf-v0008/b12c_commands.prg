REQUEST DBFNTX

FUNCTION Main()
   LOCAL cSecond := "second.ntx"
   LOCAL cTag := "MAIN"
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   dbCreateIndex("main.ntx", "KEY")
   dbCreateIndex("second.ntx", "KEY")
   dbCloseAll()

   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .T.)
   SET INDEX TO main, (cSecond)
   ? OrdCount()
   SET ORDER TO 2
   ? Upper(OrdName())
   SET ORDER TO "MAIN"
   ? Upper(OrdName())

   SET ORDER TO TAG MAIN
   ? Upper(OrdName()), OrdNumber()
   SET SCOPE TO "B", "D"
   ? OrdScope(0), OrdScope(1), OrdKeyCount()
   GO TOP
   ? RecNo()
   GO BOTTOM
   ? RecNo()

   SET SCOPEBOTTOM TO "C"
   ? OrdScope(0), OrdScope(1), OrdKeyCount()
   SET SCOPETOP TO
   ? ValType(OrdScope(0)), OrdScope(1), OrdKeyCount()
   SET SCOPETOP TO "B"
   SET SCOPE TO , "C"
   ? OrdScope(0), OrdScope(1), OrdKeyCount()

   SET SCOPE TO SubStr("XB", 2, 1)
   ? OrdScope(0), OrdScope(1), OrdKeyCount()
   SET SCOPEBOTTOM TO
   ? OrdScope(0), ValType(OrdScope(1)), OrdKeyCount()

   SET ORDER TO TAG "SECOND"
   ? Upper(OrdName()), ValType(OrdScope(0)), ValType(OrdScope(1)), OrdKeyCount()
   SET ORDER TO TAG (cTag)
   ? Upper(OrdName()), OrdScope(0), ValType(OrdScope(1)), OrdKeyCount()
   SET SCOPE TO
   ? ValType(OrdScope(0)), ValType(OrdScope(1)), OrdKeyCount()

   SET ORDER TO
   GO TOP
   ? OrdNumber(), RecNo()

   SET INDEX TO "main.ntx"
   ? OrdCount()
   SET INDEX TO (cSecond) ADDITIVE
   ? OrdCount()
   SET ORDER TO TAG SECOND
   ? Upper(OrdName())
   SET INDEX TO
   ? OrdCount()
   dbCloseAll()
RETURN NIL
