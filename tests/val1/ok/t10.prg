PROCEDURE Main()
   LOCAL s := "0.1234567890123456789012"
   QOut( Val( s ) )
   QOut( Str( Val( s ), 40, 4 ) )
   QOut( Str( Val( s ) ) )
RETURN
