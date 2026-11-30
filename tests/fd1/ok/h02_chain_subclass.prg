#include "hbclass.ch"
CREATE CLASS A
   VAR m INIT 0
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::m := x / 4
RETURN NIL
CREATE CLASS B FROM A
   VAR n INIT 0
   METHOD Mk()
ENDCLASS
METHOD Mk() CLASS B
   ::n := ::m + 1
RETURN NIL
PROCEDURE Main()
   LOCAL b := B():New()
   b:Put( 10 )
   b:Mk()
   ? b:n * 2
RETURN
