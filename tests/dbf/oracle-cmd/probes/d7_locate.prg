FUNCTION Main()
   USE people NEW
   LOCATE FOR qty > 50
   ? Found(), RecNo(), Eof()
   CONTINUE
   ? Found(), RecNo(), Eof()
   CONTINUE
   ? Found(), RecNo(), Eof()
   LOCATE FOR qty > 1000
   ? Found(), RecNo(), Eof()
   GO 3
   LOCATE FOR qty > 0 NEXT 2
   ? Found(), RecNo()
   LOCATE FOR name = "charlie"
   ? Found(), RecNo()
   LOCATE FOR qty > 0 REST
   ? Found(), RecNo()
   LOCATE FOR qty > 0 WHILE name != "alpha"
   ? Found(), RecNo()
   CLOSE DATABASES
RETURN NIL
