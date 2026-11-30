PROCEDURE Main()
   LOCAL s := "9007199254740993abc"
   QOut( Val( s ) )
   QOut( Str( Val( s ), 40, 4 ) )
   QOut( Str( Val( s ) ) )
RETURN
