FUNCTION Main()
   USE people
   GO 2
   REPLACE name WITH "x1", qty WITH 77
   ? RecNo(), name, qty
   REPLACE qty WITH qty + 1, price WITH price * 2
   ? qty, price
   REPLACE qty WITH 10, price WITH qty
   ? qty, price
   REPLACE people->qty WITH 5, people->name WITH "p5"
   ? qty, name
   REPLACE ok WITH .T., when WITH 0d20240229
   ? ok, when
   REPLACE name WITH "a", name WITH "b"
   ? name
   REPLACE field->qty WITH 6
   ? qty
   USE
   USE people
   GO 2
   ? name, qty, price
   USE
RETURN NIL
