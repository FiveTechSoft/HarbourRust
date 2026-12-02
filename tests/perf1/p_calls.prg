FUNCTION Add2( a, b )
RETURN a + b

PROCEDURE Main()
   LOCAL i, n := 0
   FOR i := 1 TO 1000000
      n := Add2( n, i )
   NEXT
   ? n
RETURN
