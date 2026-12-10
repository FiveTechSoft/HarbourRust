PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","w2.dbf","W",.F.,.F.)
   ? Transform(N,""), "|"
   dbCloseArea()
RETURN
