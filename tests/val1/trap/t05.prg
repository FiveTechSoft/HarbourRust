PROCEDURE Main()
   LOCAL s := "1234567890123456789"
   QOut( Val( s ) )
   QOut( Str( Val( s ), 40, 4 ) )
   QOut( Str( Val( s ) ) )
RETURN
