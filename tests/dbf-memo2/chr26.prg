PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE NOTE WITH "AB" + Chr( 26 ) + "CD"
   n := NOTE
   ? Len( n ), hb_StrToHex( Left( n, 2 ) )
   dbCloseArea()
RETURN
