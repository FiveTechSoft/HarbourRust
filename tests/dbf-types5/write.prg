PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","tw.dbf","W",.F.,.F.)
   dbAppend()
   ? TF, Empty(TF), "|"
   REPLACE TF WITH hb_DateTime(2026,12,10,7,30,0)
   ? TF, "|"
   REPLACE TF WITH CToD("12/11/2026")
   ? TF, "|"
   dbAppend()
   ? TF, Empty(TF), "|"
   dbCloseArea()
   dbUseArea(.T.,"DBFNTX","tw.dbf","W",.F.,.T.)
   dbGoTop()
   ? TF, "|"
   dbSkip()
   ? TF, "|"
   dbCloseArea()
RETURN
