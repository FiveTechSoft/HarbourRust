FUNCTION Main()
   LOCAL x := 50, k := 0
   USE people NEW
   LOCATE FOR qty > x
   ? Found(), RecNo()
   x := 1000
   CONTINUE
   ? Found(), RecNo(), x
   x := 0
   GO TOP
   LOCATE FOR qty > x WHILE name != "zzz"
   DO WHILE Found() .AND. k < 5
      ? RecNo()
      CONTINUE
      k++
   ENDDO
   CLOSE DATABASES
RETURN NIL
