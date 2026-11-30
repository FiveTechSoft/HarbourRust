#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 3
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
PROCEDURE Main()
   LOCAL a := A():New(), b := A():New()
   b:Put( 1.25 )
   a:n := b:n * 4 - a:n
   a:n *= b:n
   ? a:n, b:n
   a:n := Round( a:n * 3, 1 ) + 1
   ? a:n
RETURN
