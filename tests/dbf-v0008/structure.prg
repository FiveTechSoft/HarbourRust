FUNCTION Main()
   LOCAL cFile := "productos.dbf"
   LOCAL aStruct := {}
   LOCAL nWidth := 60
   LOCAL cAlias := "prod"
   AAdd(aStruct, {"CLAVE", "C", 10, 0})
   AAdd(aStruct, {"NOMBRE", "C", nWidth, 0})
   AAdd(aStruct, {"PRECIO", "N", 12, 2})
   dbCreate(cFile, aStruct)
   ? Len(aStruct)
   dbUseArea(.T., "DBFNTX", cFile, cAlias, .F., .F.)
   ? FCount()
   ? FieldPos("precio")
   ? FieldName(2)
   ? FieldLen(2)
   ? FieldDec(3)
   dbAppend()
   FieldPut(1,"ABC")
   FieldPut(2,"CAFE")
   FieldPut(3,12)
   dbCloseArea()
   USE "productos.dbf"
   ? LastRec()
   ? FieldGet(1)
   ? FieldGet(2)
   ? FieldGet(3)
   dbCloseArea()
   AAdd(aStruct, {"FECHA","D",8,0})
   AAdd(aStruct, {"ACTIVO","L",1,0})
   dbCreate("extendida", aStruct)
   USE "extendida.dbf"
   ? FCount()
   ? FieldType(4)
   ? FieldType(5)
   dbCloseArea()
RETURN NIL
