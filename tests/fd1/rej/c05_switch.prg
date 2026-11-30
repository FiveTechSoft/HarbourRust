#include "hbclass.ch"
CREATE CLASS Box
   VAR n INIT 0
   METHOD Set( x )
   METHOD Get()
ENDCLASS
METHOD Set( x ) CLASS Box
   SWITCH x
   CASE 10
      ::n := x / 4
   ENDSWITCH
RETURN NIL
METHOD Get() CLASS Box
   RETURN ::n * 2
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   QOut( b:Get() )
RETURN
