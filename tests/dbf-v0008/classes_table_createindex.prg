// Dynamic filename/key, readonly guard, indexed order and reopening.
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL cFile := "created.ntx"
   LOCAL cKey := "PRECIO"
   LOCAL nOld := 0
   oOther:cFileName := "tests/gui-native/products_edit_v4.dbf"
   oOther:cAlias := "EDIT"
   oOther:cRDD := "DBFNTX"
   ? oOther:Open()
   nOld := Select()
   oOther:CreateIndex("blocked.ntx", "CLAVE")
   oTable:cFileName := "tests/gui-native/products_v3.dbf"
   oTable:cAlias := "PROD"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   ? oTable:Open()
   dbSelectArea(Int(nOld))
   oTable:CreateIndex(cFile, cKey)
   ? Select() == nOld
   ? oTable:cIndexFile
   oTable:GoTop()
   ? oTable:RecNo()
   ? oTable:Seek("25.00")
   ? oTable:RecNo()
   ? oTable:Found()
   ? oTable:Seek("99.99")
   ? oTable:Eof()
   oTable:Close()
   ? Used()
   oTable:lReadOnly := .T.
   ? oTable:Open()
   dbSelectArea(Int(nOld))
   oTable:GoTop()
   ? oTable:RecNo()
   ? oTable:Seek("32.00")
   ? oTable:RecNo()
   ? Select() == nOld
   oTable:Close()
   oOther:Close()
RETURN NIL
