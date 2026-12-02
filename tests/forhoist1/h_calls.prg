FUNCTION Add2( a, b )
RETURN a + b

FUNCTION Twice( x )
   LOCAL i, s := 0
   FOR i := 1 TO 3
      s := s + x
   NEXT
RETURN s

PROCEDURE Main()
   LOCAL i, n := 0
   FOR i := 1 TO 1000
      n := Add2( n, Twice( i ) )
   NEXT
   ? n, i
RETURN
