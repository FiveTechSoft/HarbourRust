#include "hbclass.ch"
CREATE CLASS Box
   VAR n INIT 0
   METHOD Set( x )
   METHOD Get()
ENDCLASS
METHOD Set( x ) CLASS Box
   LOCAL i, j
   FOR i := 1 TO 1
      FOR j := 1 TO 1
         IF x > 0
            ::n := x / 4
         ENDIF
      NEXT
   NEXT
RETURN NIL
METHOD Get() CLASS Box
   RETURN ::n * 2
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   QOut( b:Get() )
RETURN
