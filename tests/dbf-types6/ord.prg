PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","c2f.dbf","W",.F.,.T.)
   dbGoTop()
   ? TF1 = TF2, TF1 <> TF2, "|"
   ? TF1 < TF2, TF1 > TF2, TF1 <= TF2, TF1 >= TF2, "|"
   dbCloseArea()
RETURN
