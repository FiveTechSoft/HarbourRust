FUNCTION Main()
   USE people NEW
   USE people2 NEW
   SELECT people
   GO 3
   SELECT people2
   GO 2
   REPLACE people->qty WITH 99
   ? people->qty, qty, Select()
   people->qty := 55
   ? people->qty, qty, Select()
   SELECT people
   ? qty, RecNo()
   CLOSE DATABASES
   USE people NEW
   GO 3
   ? qty
   CLOSE DATABASES
RETURN NIL
