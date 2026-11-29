FUNCTION Main()
   LOCAL x := 50
   USE people NEW
   LOCATE FOR qty > x
   IF .T.
      LOCAL x := 1000
      CONTINUE
      ? Found(), x
   ENDIF
RETURN NIL
