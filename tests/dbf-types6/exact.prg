PROCEDURE Main()
   LOCAL t1 := hb_DateTime(2026,12,10,7,30,0)
   dbUseArea(.T.,"DBFNTX","c2f.dbf","W",.F.,.T.)
   dbGoTop()
   ? TF1 == t1, TF1 == hb_DateTime(2026,12,10,7,30,1), "|"
   ? TF1 == CToD("12/10/2026"), "|"
   ? TF1 == TF2, "|"
   dbCloseArea()
RETURN
