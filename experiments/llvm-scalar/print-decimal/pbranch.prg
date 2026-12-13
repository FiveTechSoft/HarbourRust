PROCEDURE Main()
   LOCAL a := 4.3750, i := 0
   WHILE i < 3
      i++
      IF i != 2
         ? a, i
      ENDIF
   ENDDO
   RETURN
