FUNCTION Main()
   dbCreate("fpt_new", {{"NOTE","M",4,0}}, "DBFCDX")
   USE "fpt_new.dbf"
   dbAppend()
   ? Len(FieldGet(1))
   FieldPut(1,Replicate("X",700))
   dbCommit()
   dbCloseArea()
   USE "fpt_new.dbf"
   ? Len(FieldGet(1))
   FieldPut(1,"NUEVO")
   dbCloseArea()
   USE "fpt_new.dbf"
   ? FieldGet(1)
   FieldPut(1,"")
   dbCloseArea()
   USE "fpt_new.dbf"
   ? Len(FieldGet(1))
   dbCloseArea()
RETURN NIL
