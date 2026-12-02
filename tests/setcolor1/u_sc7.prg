PROCEDURE Main()
   ? Show( 1 )
   ? SetColor( "W/B" )
   ? Show( 2 )
RETURN
STATIC FUNCTION Show( n )
   LOCAL s := SetColor() + ""
RETURN Str( n, 1 ) + " " + s
