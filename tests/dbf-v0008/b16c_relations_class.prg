FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL xText := NIL
   LOCAL nArea := 0
   ? "CLOSED", Len(HB_CStr(oTable:Relation(1))), oTable:RSelect(1)
   dbUseArea(.T., "DBFNTX", "parent.dbf", "PARENT", .F., .T.)
   dbUseArea(.T., "DBFNTX", "child_num_ntx.dbf", "CHILD", .F., .T.)
   nArea := Select()
   SELECT PARENT
   GO TOP
   dbSetRelation("CHILD", "NUM")
   ? "ATTACH", oTable:Attach("PARENT")
   dbSelectArea(nArea)
   xText := oTable:Relation(1)
   ? "META", xText, oTable:RSelect(1), Select(), RecNo()
   ? "MISSING", Len(HB_CStr(oTable:Relation(2))), oTable:RSelect(2), Select()
   oTable:Close()
   ? "DETACH", Len(HB_CStr(oTable:Relation(1))), oTable:RSelect(1), Select(), PARENT->(DbRelation(1))
   dbCloseAll()
RETURN NIL
