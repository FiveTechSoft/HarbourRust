#include "hbclass.ch"
CREATE CLASS Box
   VAR n INIT { 1 }
   METHOD Set( x )
   METHOD Get()
ENDCLASS
METHOD Set( x ) CLASS Box
   AAdd( ::n, x / 4 )
RETURN NIL
METHOD Get() CLASS Box
   RETURN ::n[ 1 ] * 2
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   QOut( b:Get() )
RETURN
