// Validate a CDX created by the native runtime using each RDD.
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   oTable:cFileName := "tests/gui-native/products_v3.dbf"
   oTable:cAlias := "PROD"
   oTable:cRDD := "DBFCDX"
   oTable:cIndexFile := "created.cdx"
   ? oTable:Open()
   oTable:GoTop()
   ? oTable:RecNo()
   ? oTable:Seek("25.00")
   ? oTable:RecNo()
   ? oTable:Seek("32.00")
   ? oTable:RecNo()
   ? oTable:Seek("99.99")
   ? oTable:Eof()
   oTable:Close()
RETURN NIL
