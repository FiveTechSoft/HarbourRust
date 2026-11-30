#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
CREATE CLASS B FROM A
   METHOD Twice()
ENDCLASS
METHOD Twice() CLASS B
   ::n := ::n * 2
   ::n := ::n - 1
RETURN NIL
PROCEDURE Main()
   LOCAL b := B():New()
   b:Put( 2.5 )
   b:Twice()
   ? b:n
   b:Put( 7 )
   b:Twice()
   ? b:n
RETURN
