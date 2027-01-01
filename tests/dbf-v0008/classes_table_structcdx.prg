// Same-stem CreateIndex creates a production CDX and maintains it on append.
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL cFile := "prod.cdx"
   LOCAL cKey := "PRECIO"
   oTable:cFileName := "prod.dbf"
   oTable:cAlias := "STDATA"
   oTable:cRDD := "DBFCDX"
   oTable:lReadOnly := .F.
   ? oTable:Open()
   oTable:CreateIndex(cFile, cKey)
   ? oTable:Seek("25.00")
   ? oTable:RecNo()
   oTable:Append()
   oTable:FieldPut(1, "004")
   oTable:FieldPut(2, "Nuevo")
   oTable:FieldPut(3, "05.00")
   ? oTable:RecCount()
   ? oTable:Seek("05.00")
   ? oTable:RecNo()
   oTable:Close()
   oTable:lReadOnly := .T.
   ? oTable:Open()
   ? oTable:Seek("05.00")
   ? oTable:RecNo()
   ? oTable:RecCount()
   oTable:Close()
RETURN NIL
