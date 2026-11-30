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
CREATE CLASS Sub INHERIT Box
   METHOD Fill( x )
ENDCLASS
METHOD Fill( x ) CLASS Sub
   ::n := x / 4
RETURN NIL
PROCEDURE Main()
   LOCAL b := Box():New()
   LOCAL s := Sub():New()
   s:Fill( 10 )
   QOut( s:Get() )
RETURN
