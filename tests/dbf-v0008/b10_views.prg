FUNCTION Main()
   LOCAL cCondition := "ACTIVE .AND. NUM >= 2"
   dbUseArea(.T., "DBFNTX", "view_ntx.dbf", "VIEW", .F., .F.)
   SET FILTER TO ACTIVE .AND. NUM >= 2
   GO TOP
   ? RecNo()
   SKIP 2
   ? RecNo()
   GO BOTTOM
   ? RecNo()
   dbClearFilter()
   INDEX ON KEY TO "view.ntx"
   dbSetFilter(cCondition)
   GO TOP
   ? RecNo()
   ? dbSeek("A")
   ? RecNo()
   ? dbSeek("B", .T.)
   ? RecNo()
   SET DELETED ON
   dbGoto(2)
   dbDelete()
   GO TOP
   ? RecNo()
   dbGoto(2)
   dbRecall()
   SET DELETED OFF
   SET FILTER TO
   GO TOP
   ? RecNo()
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "view_cdx.dbf", "VIEW", .F., .F.)
   INDEX ON KEY TAG NORMAL
   SET FILTER TO NUM >= 2 .AND. ACTIVE
   GO TOP
   ? RecNo()
   GO BOTTOM
   ? RecNo()
   dbCloseAll()
   dbUseArea(.T., "DBFNTX", "parent.dbf", "PARENT", .F., .F.)
   dbUseArea(.T., "DBFNTX", "child_ntx.dbf", "CHILD", .F., .F.)
   INDEX ON KEY TO "child.ntx"
   SELECT PARENT
   SET RELATION TO KEY INTO CHILD
   ? Select()
   SELECT CHILD
   ? RecNo()
   SELECT PARENT
   SKIP
   SELECT CHILD
   ? RecNo()
   SELECT PARENT
   SKIP
   SELECT CHILD
   ? Eof()
   SELECT PARENT
   dbClearRelation()
   GO TOP
   dbSetRelation("CHILD", "KEY")
   SELECT CHILD
   ? RecNo()
   SELECT PARENT
   SET RELATION TO
   dbCloseAll()
RETURN NIL
