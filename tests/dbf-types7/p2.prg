PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","u.dbf","U",.F.,.F.)
   dbSkip()
   ? Transform(TF,""), "|"
   dbCloseArea()
RETURN
