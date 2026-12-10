PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","it.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE II WITH 3000000000
   ? "no llega"
   dbCloseArea()
RETURN
