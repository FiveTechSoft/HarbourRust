PROCEDURE Bump( x )
   x := x + 1
RETURN

PROCEDURE Main()
   LOCAL i, n := 0
   FOR i := 1 TO 6
      Bump( @n )
   NEXT
   ? i, n
RETURN
