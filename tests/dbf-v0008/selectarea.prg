FUNCTION Main()
   LOCAL cAlias := "prod"
   LOCAL nArea := 1
   USE "tests/gui-native/products_v3.dbf" NEW ALIAS PROD
   USE "tests/gui-native/products_edit_v4.dbf" NEW ALIAS EDIT
   ? Select()
   dbSelectArea(nArea)
   ? Select()
   dbSelectArea("edit")
   ? Select()
   dbSelectArea(cAlias)
   ? Select()
   ? FCount()
   CLOSE DATABASES
RETURN NIL
