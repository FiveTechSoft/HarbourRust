#include "hbclass.ch"
CREATE CLASS Box
   VAR n INIT 0
   METHOD Set( x )
   METHOD Get()
ENDCLASS
METHOD Set( x ) CLASS Box
   ::n := x / 4
RETURN NIL
METHOD Get() CLASS Box
   LOCAL h := { "a" => 1 }
   RETURN h[ "a" ] * 2
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   QOut( b:Get() )
RETURN
