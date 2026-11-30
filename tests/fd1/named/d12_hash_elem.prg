#include "hbclass.ch"
CREATE CLASS Box
   VAR n INIT { "a" => 1 }
   METHOD Set( x )
   METHOD Get()
ENDCLASS
METHOD Set( x ) CLASS Box
   ::n[ "a" ] := x / 4
RETURN NIL
METHOD Get() CLASS Box
   RETURN ::n[ "a" ] * 2
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   QOut( b:Get() )
RETURN
