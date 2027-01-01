// Owned writable TDBFTable; reopen and inspect the records after close.
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   oTable:cFileName := "tests/gui-native/products_v3.dbf"
   oTable:cAlias := "PROD"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   ? oTable:Open()
   ? oTable:RecCount()
   oTable:GoTop()
   oTable:FieldPut(2, "MODIFICADO")
   ? oTable:FieldGet(2)
   oTable:Append()
   oTable:FieldPut(1, "999")
   oTable:FieldPut(2, "NUEVO")
   oTable:FieldPut(3, "99.00")
   ? oTable:RecCount()
   ? oTable:RecNo()
   oTable:Delete()
   ? oTable:Deleted()
   oTable:Recall()
   ? oTable:Deleted()
   oTable:Commit()
   oTable:Close()
   ? oTable:IsConnected()
   oTable:lReadOnly := .T.
   ? oTable:Open()
   oTable:GoTop()
   ? oTable:FieldGet(2)
   oTable:GoBottom()
   ? oTable:FieldGet(1)
   ? oTable:FieldGet(2)
   ? oTable:FieldGet(3)
   ? oTable:RecCount()
   ? oTable:Deleted()
   oTable:Close()
   ? oTable:IsConnected()
RETURN NIL
