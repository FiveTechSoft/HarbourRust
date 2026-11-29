FUNCTION Main()
   LOCAL a := -1, b := -1
   USE people NEW
   SUM qty TO a
   ? a, RecNo(), Eof()
   SUM qty, qty * 2 TO a, b
   ? a, b
   SUM qty TO a FOR qty > 40
   ? a
   GO 2
   SUM qty TO a NEXT 2
   ? a, RecNo()
   SUM qty TO a FOR qty > 1000
   ? a
   CLOSE DATABASES
RETURN NIL
