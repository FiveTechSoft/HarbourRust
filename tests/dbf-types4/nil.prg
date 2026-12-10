PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","bt.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE BF WITH NIL
   ? "no llega"
   dbCloseArea()
RETURN
