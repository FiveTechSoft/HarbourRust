#include "hbclass.ch"
CREATE CLASS A
   VAR m INIT 0
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::m := x / 4
RETURN NIL
CREATE CLASS B
   VAR n INIT 0
   METHOD Take( o )
ENDCLASS
METHOD Take( o ) CLASS B
   ::n := o:m * 2
RETURN NIL
PROCEDURE Main()
   LOCAL a := A():New(), b := B():New()
   a:Put( 10 )
   b:Take( a )
   ? b:n + 1
RETURN
