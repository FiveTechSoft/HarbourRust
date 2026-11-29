FUNCTION Main()
   FIELD name, qty
   USE people
   dbGoto(3)
   ? name, qty
   Tst()
   USE
RETURN NIL
FUNCTION Tst()
   LOCAL name := "loc"
   FIELD qty
   ? name, qty
RETURN NIL
