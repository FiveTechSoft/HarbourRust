PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tw.dbf","W",.F.,.F.)
   dbAppend()
   REPLACE TF WITH NIL
   ? "no llega"
   dbCloseArea()
RETURN
