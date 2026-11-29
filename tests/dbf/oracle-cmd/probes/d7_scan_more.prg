FUNCTION Main()
   LOCAL n, t
   USE people NEW
   USE people2 NEW
   SELECT people
   GO 3
   COUNT TO n FOR qty > 10 NEXT 4
   ? n, RecNo()
   SUM qty TO t FOR qty > 10 REST
   ? t, RecNo(), Eof()
   LOCATE FOR qty > 1000 NEXT 3
   ? Found(), RecNo(), Eof()
   GO TOP
   LOCATE FOR qty > 40 .AND. name > "b"
   ? Found(), RecNo(), name
   IF Found()
      CONTINUE
      ? Found(), RecNo()
   ENDIF
   GO 6
   LOCATE FOR qty > 0 WHILE qty > 1000
   ? Found(), RecNo()
   GO 7
   LOCATE FOR qty > 0 REST
   ? Found(), RecNo()
   CLOSE DATABASES
RETURN NIL
