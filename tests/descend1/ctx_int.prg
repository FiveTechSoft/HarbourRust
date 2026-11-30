PROCEDURE Main()
   LOCAL a := 1234567890123, b := 99999999999, c := 12345678901, e := 2147483648, g := 10, h := 1234567890
   ? Descend( a )
   ? Descend( b )
   ? Descend( c )
   ? Descend( e )
   ? Descend( -a )
   ? Descend( h ), Descend( 2147483647 ), Descend( -2147483648 ), Descend( 99999999 ), Descend( 999999999 ), Descend( 9999999999 )
   ? -a, -e, Descend( g ) + 0
   ? Str( Descend( a ) ), Str( Descend( g ) ), Len( Str( Descend( 1.5 ) ) ), Transform( Descend( a ), "99999999999999999" )
   ? Descend( a ) * 2, Descend( a ) + 1, Descend( h ) - 1
RETURN
