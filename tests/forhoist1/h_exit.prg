PROCEDURE Main()
   LOCAL i, j, n := 0
   FOR i := 1 TO 100
      IF i % 7 == 0
         LOOP
      ENDIF
      IF i > 60
         EXIT
      ENDIF
      n := n + i
   NEXT
   ? i, n
   FOR i := 1 TO 10
      FOR j := 1 TO 10
         IF j > i
            EXIT
         ENDIF
         n := n + 1
      NEXT
   NEXT
   ? i, j, n
RETURN
