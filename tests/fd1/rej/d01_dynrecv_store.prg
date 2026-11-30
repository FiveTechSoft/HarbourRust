#include "hbclass.ch"
CREATE CLASS Box
   VAR n INIT 0
   METHOD Set( x )
   METHOD Get()
ENDCLASS
METHOD Set( x ) CLASS Box
   x := x
RETURN NIL
METHOD Get() CLASS Box
   RETURN ::n * 2
PROCEDURE Put( o, v )
   o:n := v / 4
RETURN
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   Put( b, 10 )
   QOut( b:Get() )
RETURN
