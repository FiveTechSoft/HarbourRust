FUNCTION G( v )
RETURN v * 2
FUNCTION H( v )
RETURN G( v ) + 1
PROCEDURE Main()
   LOCAL r := 10 / 4, i, s := 0
   ? G( r ), H( r ), G( 3 ), H( 3 )
   ? G( G( r ) )
   ? Len( Str( G( r ) ) )
RETURN
