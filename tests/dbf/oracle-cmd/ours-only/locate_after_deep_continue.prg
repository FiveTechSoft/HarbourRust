FUNCTION Main()
   LOCAL k := 0
   USE people NEW
   LOCATE FOR qty > 50
   DO WHILE k < 2
      CONTINUE
      LOCATE FOR qty < 20
      k++
   ENDDO
RETURN NIL
