#include "hbclass.ch"
CREATE CLASS Box
   VAR n INIT 0
   METHOD Wm()
   METHOD Set( x )
   METHOD Get()
ENDCLASS
METHOD Set( x ) CLASS Box
   ::n := x / 4
RETURN NIL
METHOD Get() CLASS Box
   RETURN ::Wm() * 2
METHOD Wm() CLASS Box
RETURN ::n
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   QOut( b:Get() )
RETURN
