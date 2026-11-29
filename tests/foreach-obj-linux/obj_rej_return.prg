#include "hbclass.ch"
CREATE CLASS FE
   DATA n
   METHOD New()
   METHOD __enumStart(x, lDes)
   METHOD __enumSkip(x, lDes)
   METHOD __enumStop()
ENDCLASS
METHOD New() CLASS FE
   ::n := 0
RETURN Self
METHOD __enumStart(x, lDes) CLASS FE
   ::n := 1
   x := ::n
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
   ::n := ::n + 1
   x := ::n
RETURN ::n <= 3
METHOD __enumStop() CLASS FE
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   FOR EACH x IN o
      IF x == 2
         RETURN NIL
      ENDIF
   NEXT
RETURN NIL
