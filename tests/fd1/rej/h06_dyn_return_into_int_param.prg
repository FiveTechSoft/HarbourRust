#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
FUNCTION Cmp( v )
RETURN iif( v > 3, "big", "small" )
FUNCTION Tw( o )
RETURN o:n * 2
PROCEDURE Main()
   LOCAL a := A():New()
   a:Put( 2.5 )
   ? Cmp( Tw( a ) )
RETURN
