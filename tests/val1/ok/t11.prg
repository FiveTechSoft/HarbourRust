PROCEDURE Main()
   LOCAL s := "12345678901234567.5"
   QOut( Val( s ) )
   QOut( Str( Val( s ), 40, 4 ) )
   QOut( Str( Val( s ) ) )
RETURN
