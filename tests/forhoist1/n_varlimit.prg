PROCEDURE Main()
   LOCAL i, lim := 5, n := 0
   FOR i := 1 TO lim
      n := n + i
      lim := 3
   NEXT
   ? i, n, lim
   FOR i := 1 TO lim + 2
      n := n + i
   NEXT
   ? i, n
RETURN
