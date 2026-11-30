PROCEDURE Main()
   LOCAL s := "99999999999999999999"
   QOut( Val( s ) )
   QOut( Str( Val( s ), 40, 4 ) )
   QOut( Str( Val( s ) ) )
RETURN
