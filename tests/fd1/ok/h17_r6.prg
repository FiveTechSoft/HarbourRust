#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
PROCEDURE Main()
   LOCAL a := A():New(), s := "abcdef", arr := { 1, 2, 3 }
   a:Put( 2.5 )
   ? Asc( "A" ) + a:n
RETURN
