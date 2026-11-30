FUNCTION Main()
   FIELD name, qty IN people
   USE people
   dbGoto(4)
   ? name, qty
   USE
RETURN NIL
