PROCEDURE Main()
   LOCAL i, n := 0
   FOR i := 1 TO 20
      n := n + i
      i := i + 1
   NEXT
   ? i, n
   FOR i := 1 TO 3
      ? i, n
      n := n * 2
   NEXT
   ? i, n
   FOR i := 10 TO 1 STEP -3
      n := n + i
   NEXT
   ? i, n
RETURN
