PROCEDURE Main()
   LOCAL s := "100000000000000000000.5"
   QOut( Val( s ) )
   QOut( Str( Val( s ), 40, 4 ) )
   QOut( Str( Val( s ) ) )
RETURN
