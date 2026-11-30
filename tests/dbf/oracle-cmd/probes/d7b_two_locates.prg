FUNCTION Main()
   LOCAL c := 1
   USE people NEW
   IF c == 1
      LOCATE FOR qty > 50
   ELSE
      LOCATE FOR qty < 20
   ENDIF
   ? Found(), RecNo()
   c := 1
   IF c == 1
      LOCATE FOR qty > 50
   ELSE
      LOCATE FOR qty < 20
   ENDIF
   CONTINUE
   ? Found(), RecNo()
   CLOSE DATABASES
RETURN NIL
