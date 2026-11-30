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
   FOR k := 1 TO 2
      ? x[ k ]
   NEXT
RETURN
