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
   LOCAL x, k
   x := { 1, 2, 3 }
   a:Put( 2.5 )
   k := a:n
   x[ k ] := 9
   ? x[1], x[2], x[3], Len( x )
RETURN
