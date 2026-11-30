FUNCTION Get( s )
RETURN Val( s )
PROCEDURE Main()
   LOCAL d := Get( "2" + "5" )
   LOCAL e := Get( "1" )
   ? Left( "abcdef", d )
   ? Left( "abcdef", e )
RETURN
