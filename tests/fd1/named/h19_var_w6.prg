#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
PROCEDURE Main()
   LOCAL a := A():New()
   LOCAL k, y
   y := { { 1, 2 }, { 3, 4 } }
   a:Put( 2.5 )
   k := a:n
   y[ k ][ 1 ] := 7
   ? y[1][1], y[2][1]
RETURN
