FUNCTION Main()
   LOCAL cSaved := HB_CStr("")
   LOCAL nRelation := 1
   ? "CLOSED", Len(DbRelation(1)), DbRSelect(1)
   dbUseArea(.T., "DBFNTX", "parent.dbf", "PARENT", .F., .T.)
   dbUseArea(.T., "DBFNTX", "child_num_ntx.dbf", "LOW", .F., .T.)
   dbUseArea(.T., "DBFNTX", "child_ntx.dbf", "HIGH", .F., .T.)
   dbSetIndex("child.ntx")
   dbUseArea(.T., "DBFCDX", "child_cdx.dbf", "CDXCHILD", .F., .T.)
   dbSetOrder(1)
   SELECT PARENT
   GO TOP
   dbSetRelation("HIGH", "key")
   dbAddRelation("LOW", "NUM")
   dbAddRelation("CDXCHILD", "Key")
   cSaved := DbRelation(nRelation)
   ? "FIRST", cSaved, DbRSelect(nRelation), DbRelation(2), DbRSelect(2), DbRelation(3), DbRSelect(3)
   ? "BOUNDS", Len(DbRelation(0)), DbRSelect(0), Len(DbRelation(4)), DbRSelect(-1)
   ? "CURSOR", Select(), RecNo(), HIGH->(RecNo()), LOW->(RecNo()), CDXCHILD->(RecNo())
   ? "COUNTS", DbInfo(22)
   SELECT HIGH
   ? "LOCAL", Len(DbRelation(1)), DbRSelect(1)
   ? "ALIAS", PARENT->(DbRelation(1)), PARENT->(DbRSelect(2)), Select(), RecNo()
   dbCloseArea()
   SELECT PARENT
   ? "REMOVE", DbRelation(1), DbRSelect(1), DbRelation(2), DbRSelect(2), Len(DbRelation(3)), DbRSelect(3)
   ? "OWN", cSaved
   dbUseArea(.T., "DBFNTX", "child_ntx.dbf", "HIGH", .F., .T.)
   dbSetIndex("child.ntx")
   SELECT PARENT
   dbAddRelation("HIGH", "KEY")
   SET RELATION TO NUM INTO LOW ADDITIVE
   ? "REOPEN", DbRelation(1), DbRSelect(1), DbRelation(2), DbRSelect(2), DbRelation(3), DbRSelect(3)
   SKIP
   ? "SYNC", Select(), RecNo(), HIGH->(RecNo()), LOW->(RecNo()), CDXCHILD->(RecNo())
   SET RELATION TO KEY INTO CDXCHILD
   ? "REPLACE", DbRelation(1), DbRSelect(1), Len(DbRelation(2)), DbRSelect(2), DbInfo(22)
   dbClearRelation()
   ? "CLEAR", Len(DbRelation(1)), DbRSelect(1), DbInfo(22), cSaved
   dbCloseAll()
   ? "END", Len(DbRelation(1)), DbRSelect(1), cSaved
RETURN NIL
