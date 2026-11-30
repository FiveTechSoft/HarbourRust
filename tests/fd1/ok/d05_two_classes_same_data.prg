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
CREATE CLASS Other
   VAR n INIT 0
   METHOD Fill( x )
   METHOD Get()
ENDCLASS
METHOD Fill( x ) CLASS Other
   ::n := x / 4
RETURN NIL
METHOD Get() CLASS Other
RETURN ::n * 2
PROCEDURE Main()
   LOCAL b := Box():New()
   LOCAL o := Other():New()
   o:Fill( 10 )
   b:Set( 3 )
   QOut( b:Get(), o:Get() )
RETURN
