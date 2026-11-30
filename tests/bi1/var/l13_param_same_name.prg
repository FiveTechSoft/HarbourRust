FUNCTION G( n )
RETURN Str( n )
PROCEDURE Main()
   LOCAL n := 1234567890
   QOut( Str( n ) )
   QOut( G( 4294967294 + 1 ) )
RETURN
