PROCEDURE Main()
   LOCAL s := "-9223372036854775809"
   QOut( Val( s ) )
   QOut( Str( Val( s ), 40, 4 ) )
   QOut( Str( Val( s ) ) )
RETURN
