FUNCTION F( a, b )
RETURN b
PROCEDURE Main()
   LOCAL d
   d := F( 1, .5 )
   ? Left( "abcdef", d + 2 )
RETURN
