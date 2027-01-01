FUNCTION Main()
   LOCAL cFile := "v0008_b01c1_test"
   LOCAL cOther := "v0008_b01c1_other.dbf"
   dbCreate(cFile, {{"CLAVE","C",10,0},{"IMPORTE","N",10,2}})
   USE "v0008_b01c1_test.dbf"
   ? FCount()
   ? FieldPos("IMPORTE")
   ? LastRec()
   dbCloseArea()
   dbCreate(cOther, {{"ACTIVO","L",1,0}})
   USE "v0008_b01c1_other.dbf"
   ? FCount()
   ? FieldPos("ACTIVO")
   dbCloseArea()
RETURN NIL
