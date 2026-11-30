#include "hbclass.ch"
CREATE CLASS Val
   VAR n INIT 1
ENDCLASS
FUNCTION Gf( f )
   IF f
      RETURN NIL
   ENDIF
RETURN Val( "2" )
PROCEDURE Main()
   LOCAL y := Gf( .F. ) * 1
   QOut( y )
RETURN
