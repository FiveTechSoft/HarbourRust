FUNCTION Main()
   LOCAL aStruct := {}
   LOCAL cFile := "memo_dynamic"
   dbCreate("memo_literal", {{"NOTE","M",10,0}})
   USE "memo_literal.dbf"
   dbAppend()
   ? Len(FieldGet(1))
   FieldPut(1,"LITERAL")
   dbCloseArea()
   USE "memo_literal.dbf"
   ? FieldGet(1)
   dbCloseArea()
   AAdd(aStruct,{"CODE","C",10,0})
   AAdd(aStruct,{"NOTE","M",10,0})
   dbCreate(cFile,aStruct)
   dbUseArea(.T.,"DBFNTX","memo_dynamic.dbf","MEMOS",.F.,.F.)
   ? FCount()
   ? FieldType(2)
   ? FieldLen(2)
   dbAppend()
   FieldPut(1,"ABC")
   FieldPut(2,Replicate("X",700))
   dbCommit()
   dbCloseArea()
   USE "memo_dynamic.dbf"
   ? FieldGet(1)
   ? Len(FieldGet(2))
   FieldPut(2,"")
   dbCloseArea()
   USE "memo_dynamic.dbf"
   ? Len(FieldGet(2))
   dbCloseArea()
RETURN NIL
