FUNCTION Main()
   LOCAL i
   USE people NEW
   GO 1
   LOCATE FOR qty > 50 RECORD 3
   ? Found(), RecNo(), Eof()
   LOCATE FOR qty > 1000 RECORD 2
   ? Found(), RecNo(), Eof()
   FOR i := 1 TO 3
      GO TOP
      LOCATE FOR qty > 10 RECORD i
      ? i, Found(), RecNo()
   NEXT
   DO WHILE .T.
      LOCATE FOR qty > 0 RECORD 2
      ? Found(), RecNo()
      EXIT
   ENDDO
   CLOSE DATABASES
RETURN NIL
