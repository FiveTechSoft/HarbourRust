#include "hbclass.ch"
CREATE CLASS FE
   DATA n
   METHOD New()
   METHOD __enumStart(x, lDes)
   METHOD __enumSkip(x)
   METHOD __enumStop()
ENDCLASS
METHOD New() CLASS FE
   ::n := 0
RETURN Self
METHOD __enumStart(x, lDes) CLASS FE
   ::n := 1
   x := 1.5
RETURN .T.
METHOD __enumSkip(x) CLASS FE
   ::n := ::n + 1
   IF ::n == 2
      x := 2.25
      RETURN .T.
   ENDIF
RETURN .F.
METHOD __enumStop() CLASS FE
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   FOR EACH x IN o
      ? ValType(x), x
   NEXT
RETURN NIL
