#include "hbclass.ch"
CREATE CLASS Cm
   METHOD Log()
ENDCLASS
METHOD Log() CLASS Cm
RETURN 1
FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Log( 10 )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 1
   QOut( y )
RETURN
