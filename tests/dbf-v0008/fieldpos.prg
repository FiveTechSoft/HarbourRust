FUNCTION Main()
   LOCAL cField := "producto"

   ? FieldPos("CLAVE")

   USE "tests/gui-native/products_v3.dbf"

   ? FieldPos("CLAVE")
   ? FieldPos(cField)
   ? FieldPos("PRECIO")
   ? FieldPos("INEXISTENTE")
   ? FCount()

   dbCloseArea()
   ? FieldPos("CLAVE")
RETURN NIL
