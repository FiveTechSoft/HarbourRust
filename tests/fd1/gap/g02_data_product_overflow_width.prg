#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   VAR t INIT 0
   METHOD Put( x )
   METHOD Mix( y )
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
METHOD Mix( y ) CLASS A
   ::t := ::n + y
   ::t := ::t * ::n
RETURN NIL
PROCEDURE Main()
   LOCAL a := A():New()
   a:Put( 0.5 )
   a:Mix( 3 )
   ? a:t
   a:Put( 9007199254740992 )
   a:Mix( 1 )
   ? a:t
RETURN
