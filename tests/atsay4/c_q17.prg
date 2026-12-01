PROCEDURE Main()
   LOCAL a := { "ab", 5 }
   DevOut( a[ 1 ] )
   DevOut( a[ 2 ] )
   DispOutAt( 1, 0, Left( "xyz", 2 ) )
   DispOutAt( 2, Len( "ab" ), SubStr( "hello", 2, 3 ) )
   ? Row(), Col()
RETURN
