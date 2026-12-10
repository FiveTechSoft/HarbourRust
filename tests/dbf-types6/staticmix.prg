PROCEDURE Main()
   LOCAL t1 := hb_DateTime(2026,12,10,7,30,0)
   ? t1 = CToD("12/10/2026"), t1 < CToD("12/11/2026"), "|"
RETURN
