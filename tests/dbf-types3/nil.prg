PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","yt.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE YY WITH NIL
   ? "no llega"
   dbCloseArea()
RETURN
