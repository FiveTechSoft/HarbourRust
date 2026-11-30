PROCEDURE Bump( x )
   x := x + 1
RETURN
PROCEDURE Main()
   LOCAL n := 1234567890
   Bump( @n )
   QOut( Str( n ) )
RETURN
