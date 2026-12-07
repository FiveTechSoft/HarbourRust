PROCEDURE Main()
   dbCreate( "rt1", { { "NAME", "C", 6, 0 }, { "QTY", "N", 4, 0 }, { "OK", "L", 1, 0 } } )
   USE rt1 NEW EXCLUSIVE
   ? LastRec(), Eof(), FCount()
   APPEND BLANK
   REPLACE name WITH "ab", qty WITH 7, ok WITH .T.
   APPEND BLANK
   REPLACE name WITH "cd", qty WITH 9
   ? LastRec()
   GO TOP
   ? name, qty, ok
   SKIP
   ? name, qty, ok
   SKIP
   ? Eof()
   USE
RETURN
