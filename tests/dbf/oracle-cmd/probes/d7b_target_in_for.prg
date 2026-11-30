FUNCTION Main()
   LOCAL n := 99, s := 99, t := 5
   USE people NEW
   COUNT TO n FOR n < 3
   ? n, RecNo(), Eof()
   SUM qty TO s FOR s < 100
   ? s, RecNo(), Eof()
   SUM qty, qty * 2 TO s, t FOR t < 1000
   ? s, t
   CLOSE DATABASES
RETURN NIL
