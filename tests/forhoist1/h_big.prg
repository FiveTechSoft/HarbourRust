PROCEDURE Main()
   LOCAL i, n := 0
   FOR i := 2147483640 TO 2147483647
      n := n + 1
   NEXT
   ? i, n
   FOR i := -2147483648 TO -2147483645
      n := n + 1
   NEXT
   ? i, n
   FOR i := 1 TO 2147483648
      IF i > 5
         EXIT
      ENDIF
   NEXT
   ? i
RETURN
