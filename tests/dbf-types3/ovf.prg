PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","yt.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE YY WITH 10000000000000000.0
   ? "no llega"
   dbCloseArea()
RETURN
