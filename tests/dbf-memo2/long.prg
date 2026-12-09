PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE NOTE WITH Replicate( "c", 700 )
   n := NOTE
   ? RecNo(), Len( n ), Left( n, 3 ) + Right( n, 3 ) + "|"
   dbCloseArea()
RETURN
