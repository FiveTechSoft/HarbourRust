REQUEST DBFNTX, DBFCDX

FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "view_ntx.dbf", "VIEW", .F., .F.)
   dbSetFilter({|| RecNo() >= 2 .AND. RecNo() <= 4})
   GO TOP
   ? RecNo()
   SKIP
   ? RecNo()
   GO BOTTOM
   ? RecNo()
   dbClearFilter()
   dbSetFilter({|| NUM >= 2 .AND. NUM < 4})
   GO TOP
   ? RecNo()
   GO BOTTOM
   ? RecNo()
   dbClearFilter()
   dbEval({|| Visit()}, {|| RecNo() >= 4})
   GO TOP
   dbEval({|| Visit()}, {|| RecNo() >= 2}, NIL, 3)
   dbGoto(2)
   dbEval({|| Visit()}, NIL, {|| RecNo() < 4})
   dbEval({|| Visit()}, NIL, NIL, NIL, 4)
   dbGoto(4)
   dbEval({|| Visit()}, NIL, NIL, NIL, NIL, .T.)
   dbCloseAll()
   dbUseArea(.T., "DBFNTX", "parent.dbf", "PARENT", .F., .F.)
   dbUseArea(.T., "DBFNTX", "child_ntx.dbf", "CHILD", .F., .F.)
   dbUseArea(.T., "DBFNTX", "other.dbf", "OTHER", .F., .F.)
   SELECT PARENT
   SET RELATION TO NUM INTO CHILD
   SET RELATION TO NUM INTO OTHER ADDITIVE
   SELECT CHILD
   ? RecNo()
   SELECT OTHER
   ? RecNo()
   SELECT PARENT
   SKIP
   SELECT CHILD
   ? RecNo()
   SELECT OTHER
   ? RecNo()
   SELECT PARENT
   SET RELATION TO
   dbCloseAll()
RETURN NIL

FUNCTION Visit()
   ? RecNo()
RETURN 1
