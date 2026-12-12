PROC Main()
   LOCAL publ := 1
   LOCAL priv := 2
   publ++
   priv := 9
   ? publ, priv, publi(), priva(), privat()
RETURN
STATIC FUNCTION publi()
RETURN 3
STATIC FUNCTION priva()
RETURN 4
STATIC FUNCTION privat()
RETURN 5
