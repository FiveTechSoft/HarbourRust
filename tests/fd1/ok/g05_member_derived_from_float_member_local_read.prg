#include "hbclass.ch"
CREATE CLASS A
   VAR m INIT 0
   VAR n INIT 0
   METHOD Put( x )
   METHOD Mk()
   METHOD Get()
ENDCLASS
METHOD Put( x ) CLASS A
   ::m := x / 4
RETURN NIL
METHOD Mk() CLASS A
   ::n := ::m * 2
RETURN NIL
METHOD Get() CLASS A
   LOCAL r
   r := ::n + 1
RETURN r
PROCEDURE Main()
   LOCAL a := A():New()
   a:Put( 10 )
   a:Mk()
   ? a:Get()
RETURN
