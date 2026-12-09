PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE NOTE WITH Replicate( "d", 511 )
   n := NOTE
   ? Len( n )
   REPLACE NOTE WITH Replicate( "e", 513 )
   n := NOTE
   ? Len( n )
   dbCloseArea()
RETURN
