PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","w.dbf","W",.F.,.T.)
   dbGoTop()
   REPLACE NOTE WITH "x"
   ? "no llega"
   dbCloseArea()
RETURN
