PROC Main()
   LOCAL publ := 50
   PUBL spoon := 10
   PUBL += 2
   PUBL spoon := 12
   Priv receipt := 44
   PRIVA()
   ? publ, spoon, receipt, ( PRIVA() + 3 )
RETURN
STATIC FUNCTION priva()
RETURN 44
