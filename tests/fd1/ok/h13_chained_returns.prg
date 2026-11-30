FUNCTION Tw( x )
RETURN x * 2
FUNCTION Fw( x )
RETURN Tw( x ) + 1
PROCEDURE Main()
   LOCAL a := 5, r := 10 / 4
   ? Fw( a ), Fw( r ), Tw( Tw( r ) )
RETURN
