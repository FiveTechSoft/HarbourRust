PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","ft.dbf","W",.F.,.F.)
   dbGoTop()
   REPLACE FF WITH 123456789012
   dbCloseArea()
RETURN
