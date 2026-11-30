FUNCTION Tw( x )
RETURN x * 2
FUNCTION Pr( a, b )
RETURN a * b
PROCEDURE Main()
   LOCAL i := Tw( 3 ), r := 10 / 4
   LOCAL big := 3037000499
   ? i, Tw( r )
   ? Pr( 2147483647, 2147483647 ), Pr( 100000, 100000 )
RETURN
