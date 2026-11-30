#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   METHOD New()
   METHOD __enumStop()
ENDCLASS
METHOD New() CLASS P
   ::a := 1
   ::b := 2
RETURN Self
METHOD __enumStop() CLASS P
   ? "stop ran"
RETURN NIL
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x
      IF x == 1
         EXIT
      ENDIF
   NEXT
   ? "after"
RETURN NIL
