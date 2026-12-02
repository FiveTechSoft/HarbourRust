PROCEDURE Main()
   LOCAL i, n := 0
   BEGIN SEQUENCE
      FOR i := 1 TO 9
         IF i == 4
            BREAK
         ENDIF
         n := n + 1
      NEXT
   RECOVER
      ? "recovered", i, n
   END SEQUENCE
   ? i, n
RETURN
