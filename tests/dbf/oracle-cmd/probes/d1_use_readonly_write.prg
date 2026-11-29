FUNCTION Main()
   USE people READONLY
   dbGoto(2)
   ? qty
   REPLACE qty WITH 5
   ? "not reached"
RETURN NIL
