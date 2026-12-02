PROCEDURE Main()
   LOCAL i, j, k, n := 0
   FOR i := 1 TO 40
      FOR j := 1 TO 30
         FOR k := 1 TO 3
            n := n + i * j - k
         NEXT
      NEXT
   NEXT
   ? n, i, j, k
RETURN
