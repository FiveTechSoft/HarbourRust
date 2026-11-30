#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Put( x )
   METHOD Cmp( v )
   METHOD Own()
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
METHOD Cmp( v ) CLASS A
RETURN iif( v > 3, "big", "small" )
METHOD Own() CLASS A
RETURN ::Cmp( ::n )
PROCEDURE Main()
   LOCAL a := A():New(), s := "abcdef", arr := { 1, 2, 3 }
   a:Put( 2.5 )
   ? PadR( "ab", a:n ) + "|"
RETURN
