PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","it.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE II WITH NIL
   ? "no llega"
   dbCloseArea()
RETURN
