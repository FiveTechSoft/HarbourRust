FUNCTION Main()
   FIELD qty
   PRIVATE qty := "memvar"
   USE people
   dbGoto(2)
   ? qty
   USE
RETURN NIL
