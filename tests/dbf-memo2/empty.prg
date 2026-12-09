PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE NOTE WITH ""
   n := NOTE
   ? RecNo(), Len( n ), Empty( NOTE )
   dbCloseArea()
RETURN
