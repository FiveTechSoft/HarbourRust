REQUEST DBFNTX, DBFCDX
FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "view_ntx.dbf", "VIEW", .F., .F.)
   INDEX ON KEY TO "common.ntx"
   SET FILTER TO ACTIVE .AND. NUM >= 2
   GO TOP
   ? RecNo()
   SKIP
   ? RecNo()
   GO BOTTOM
   ? RecNo()
   ? dbSeek("A")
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
   dbUseArea(.T., "DBFNTX", "parent.dbf", "PARENT", .F., .F.)
   dbUseArea(.T., "DBFNTX", "child_ntx.dbf", "CHILD", .F., .F.)
   INDEX ON KEY TO "relate.ntx"
   SELECT PARENT
   SET RELATION TO KEY INTO CHILD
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
   SET RELATION TO
   dbCloseAll()
RETURN NIL
