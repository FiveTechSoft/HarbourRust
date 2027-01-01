// Native-only declarative creation and automatic production bag reopen.
FUNCTION Main()
   dbUseArea(.T., "DBFCDX", "tagged.dbf", "TAGDB", .F., .F.)
   INDEX ON PRECIO TAG PRICE
   ? dbSeek("25.00")
   ? RecNo()
   dbCloseArea()
   dbUseArea(.T., "DBFCDX", "tagged.dbf", "TAGDB", .F., .T.)
   dbSetOrder(1)
   ? dbSeek("32.00")
   ? RecNo()
   dbCloseArea()
RETURN NIL
