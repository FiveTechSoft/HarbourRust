PROCEDURE Main()
   LOCAL s := "123456789012345678901234567890.5"
   QOut( Val( s ) )
   QOut( Str( Val( s ), 40, 4 ) )
   QOut( Str( Val( s ) ) )
RETURN
