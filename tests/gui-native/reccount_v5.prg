// Regression for missing PE64 RecCount symbol.
FUNCTION Main()
   ? "Cerrado:", RecCount()
   dbUseArea(.T., "DBFNTX", "tests/gui-native/products_v3.dbf", "PROD", .F., .T.)
   ? "Abierto:", RecCount()
   dbCloseArea()
   ? "Cerrado:", RecCount()
RETURN NIL
