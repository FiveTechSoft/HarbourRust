PROCEDURE Main()
   LOCAL a := Array( 16 ), i, j, n := 0
   FOR i := 1 TO 16
      a[ i ] := i
   NEXT
   FOR j := 1 TO 100000
      FOR i := 1 TO 16
         n := n + a[ i ]
      NEXT
   NEXT
   ? n
RETURN
