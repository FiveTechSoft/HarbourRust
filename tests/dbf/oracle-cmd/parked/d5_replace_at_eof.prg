FUNCTION Main()
   USE people
   GO BOTTOM
   SKIP
   ? RecNo(), Eof()
   REPLACE qty WITH 9
   ? RecNo(), Eof(), qty
   USE
RETURN NIL
