PROCEDURE Main()
   LOCAL a := 1234567890123, v, w, x := 999999999.996, y := 999999999.994, z := 9999999999.996, u := 9999999999.994, t := -999999999.996, q := -9999999999.994
   ? Descend( x ), Descend( y ), Descend( z ), Descend( u )
   ? Descend( t ), Descend( q ), Descend( 999999999 ), Descend( 1000000000 ), Descend( -1000000000 ), Descend( -9999999999 ), Descend( 9999999999 ), Descend( 10000000000 )
   v := Descend( a ); ? v, Str( v ), Str( v, 20, 2 ), Len( Str( v ) )
   w := Descend( 5 ); ? w, Str( w )
   v := Descend( -a ); w := v + 1; ? v, w
   ? Descend( a ) + 0, Descend( a ) * 1, Abs( Descend( a ) ), Int( Descend( a ) )
   ? "[" + Str( Descend( 12 ) ) + "]", "[" + Str( Descend( a ) ) + "]"
RETURN
