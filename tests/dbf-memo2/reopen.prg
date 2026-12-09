PROCEDURE Main()
   LOCAL n
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE NOTE WITH "persiste"
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.F.)
   dbGoTop()
   n := NOTE
   ? RecNo(), n + "|"
   dbCloseArea()
RETURN
