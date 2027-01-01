// Two read-only tables. Verify restoration of area, position and ownership.
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL nOld := 0
   dbUseArea(.T., "DBFNTX", "tests/gui-native/products_edit_v4.dbf", "EDIT", .F., .T.)
   nOld := Select()
   ? oOther:Attach("edit")
   oTable:cFileName := "tests/gui-native/products_v3.dbf"
   oTable:cAlias := "PROD"
   oTable:cRDD := "DBFNTX"
   ? oTable:Open()
   dbSelectArea(Int(nOld))
   ? oTable:FieldCount()
   ? oTable:FieldPos("producto")
   ? oTable:FieldName(2)
   ? oTable:FieldType(2)
   ? oTable:FieldLen(2)
   ? oTable:FieldDec(2)
   ? oTable:RecCount()
   oTable:GoTop()
   oTable:Skip(1)
   ? oTable:RecNo()
   ? oTable:FieldGet(1)
   ? Select()
   oOther:Close()
   ? Used()
   oTable:Close()
   ? oTable:IsConnected()
   ? Select()
   dbCloseArea()
RETURN NIL
