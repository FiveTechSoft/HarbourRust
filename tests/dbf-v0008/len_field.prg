FUNCTION Main()
   LOCAL a := {10,20}
   ? Len(a)
   ? Len("HOLA")
   ? Len("")
   dbCreate("len_field", {{"TEXTO","C",10,0}})
   dbUseArea(.T., "DBFNTX", "len_field.dbf", "LENFIELD", .F., .F.)
   dbAppend()
   FieldPut(1,"ABC")
   ? Len(FieldGet(1)) == Len(FieldGet(1))
   ? Len(FieldGet(1)) >= 3
   dbCloseArea()
RETURN NIL
