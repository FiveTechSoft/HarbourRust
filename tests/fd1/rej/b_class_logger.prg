#include "hbclass.ch"
CREATE CLASS Logger
   VAR n INIT 0
   METHOD Log( x )
ENDCLASS
METHOD Log( x ) CLASS Logger
   ::n := x
RETURN Self
FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Log( 10 )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 1
   QOut( y )
RETURN
