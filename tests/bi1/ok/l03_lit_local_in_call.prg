FUNCTION F( x )
RETURN Str( 1234567890 ) + "|" + ValType( x )
PROCEDURE Main()
   LOCAL n := 1234567890
   QOut( F( n ) )
   QOut( Str( n ) )
   QOut( Str( n ) + Str( n ) )
   QOut( Str( n ) + Str( n + 0 ) )
RETURN
