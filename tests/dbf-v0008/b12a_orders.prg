REQUEST DBFNTX
FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   dbCreateIndex("main.ntx", "KEY")
   ? OrdName(), OrdNumber(), OrdName(1), OrdNumber("MAIN")
   ? OrdKeyCount()
   ? OrdKeyGoto(3), RecNo(), OrdKeyNo()
   ? ValType(OrdScope(0, "B"))
   ? ValType(OrdScope(1, "D"))
   ? OrdScope(0), OrdScope(1)
   ? OrdKeyCount()
   GO TOP
   ? RecNo(), OrdKeyNo()
   ? OrdKeyGoto(2), RecNo(), OrdKeyNo()
   GO BOTTOM
   ? RecNo(), OrdKeyNo()
   ? dbSeek("A")
   ? dbSeek("D"), RecNo()
   ? OrdScope(0, NIL)
   ? OrdKeyCount()
   ? OrdScope(1, NIL)
   ? OrdKeyCount()
   dbCloseAll()
RETURN NIL
