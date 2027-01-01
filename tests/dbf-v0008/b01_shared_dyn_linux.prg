FUNCTION Main()
   LOCAL aRows := {{"CLAVE","C",10,0},{"PRECIO","N",12,2}}
   aRows[1][1] := "NUEVO"
   dbCreate("shared_dyn.dbf",aRows)
   USE "shared_dyn.dbf"
   ? FCount(),FieldName(1),FieldType(1),FieldDec(2)
   dbCloseArea()
RETURN NIL
