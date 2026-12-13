PROCEDURE Main()
   LOCAL source := "", dest, i
   source := source + "q"
   dest := source
   FOR i := 1 TO 4
      source := source + "x"
      IF i == 2
         LOOP
      ENDIF
      IF i == 4
         EXIT
      ENDIF
      dest := source
   NEXT
   OutStd( dest, source )
   RETURN
