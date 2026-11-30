FUNCTION Main()
   LOCAL n := -1, m
   USE people NEW
   COUNT TO n
   ? n, RecNo(), Eof()
   COUNT TO n FOR qty > 40
   ? n, RecNo(), Eof()
   GO 2
   COUNT TO n NEXT 3
   ? n, RecNo()
   GO 2
   COUNT TO n REST
   ? n, RecNo(), Eof()
   GO 3
   COUNT TO n RECORD 5
   ? n, RecNo()
   COUNT TO n WHILE qty < 100
   ? n, RecNo()
   GO TOP
   COUNT TO n FOR qty > 1000
   ? n, RecNo(), Eof()
   m := 0
   COUNT TO m
   ? m
   CLOSE DATABASES
RETURN NIL
