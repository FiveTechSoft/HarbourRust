#include "hbclass.ch"
CREATE CLASS A
   VAR m INIT 0
   VAR n INIT 0
   METHOD Put( x )
   METHOD Mk()
ENDCLASS
METHOD Put( x ) CLASS A
   ::m := x / 4
RETURN NIL
METHOD Mk() CLASS A
   ::n := ::m + 1
RETURN NIL
CREATE CLASS C
   METHOD n()
ENDCLASS
METHOD n() CLASS C
RETURN 5
PROCEDURE Main()
   LOCAL a := A():New()
   a:Put( 10 )
   a:Mk()
   ? a:n * 2
RETURN
