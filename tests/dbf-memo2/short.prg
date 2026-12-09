PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE NOTE WITH "hello"
   n := NOTE
   ? RecNo(), Len( n ), n + "|"
   dbSkip()
   n := NOTE
   ? RecNo(), Len( n ), Left( n, 5 ) + "|"
   dbCloseArea()
RETURN
