PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","c1.dbf","W",.F.,.T.)
   dbGoTop()
   ? TF = CToD("12/10/2026"), TF = CToD("12/11/2026"), "|"
   ? TF < CToD("12/10/2026"), TF > CToD("12/10/2026"), TF <= CToD("12/10/2026"), "|"
   ? TF < CToD("12/11/2026"), TF > CToD("12/09/2026"), "|"
   ? CToD("12/10/2026") = TF, CToD("12/11/2026") = TF, "|"
   dbCloseArea()
RETURN
