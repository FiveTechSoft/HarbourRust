FUNCTION Main()
   LOCAL cName := "clave"
   LOCAL cKind := "c"
   LOCAL cPrice := "precio"
   LOCAL cNumber := "n"
   LOCAL aStruct := {}
   LOCAL aRows := {{cName,cKind,10,0},{cPrice,cNumber,12,2}}
   AAdd(aStruct,{cName,cKind,10,0})
   AAdd(aStruct,{cPrice,cNumber,12,2})
   cName := "nuevo"
   dbCreate("dynamic1.dbf",aStruct)
   USE "dynamic1.dbf"
   ? FCount(),FieldName(1),FieldType(1),FieldName(2),FieldDec(2)
   dbCloseArea()
   ASize(aRows,1)
   AAdd(aRows,{cName,cKind,15,0})
   dbCreate("dynamic2.dbf",aRows)
   USE "dynamic2.dbf"
   ? FCount(),FieldName(1),FieldName(2),FieldLen(2)
   dbCloseArea()
RETURN NIL
