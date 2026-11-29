FUNCTION Main()
   FIELD qty
   FIELD price IN people
   USE people
   dbGoto(2)
   qty := 99
   price := 1.5
   ? qty, price
   ? people->qty
   USE
RETURN NIL
