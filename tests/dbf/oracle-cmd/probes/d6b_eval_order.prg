FUNCTION Main()
   USE people NEW
   USE people2 NEW
   SELECT people
   GO 3
   SELECT people2
   GO 2
   ? people->qty, qty, Select()
   REPLACE people->qty WITH qty + 1
   ? people->qty, qty, Select()
   people->qty := qty + 1
   ? people->qty, qty, Select()
   REPLACE people->qty WITH qty + 1, qty WITH people->qty + 1, people->name WITH name
   ? people->qty, qty, people->name, name, Select()
   CLOSE DATABASES
RETURN NIL
