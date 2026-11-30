#include "hbclass.ch"
CREATE CLASS Cm
   METHOD Val()
ENDCLASS
METHOD Val() CLASS Cm
RETURN 1
FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Val( "2" )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 1
   QOut( y )
RETURN
