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
   x := { 1 }
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
RETURN .F.
METHOD __enumStop() CLASS FE
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   x := { 9, 9 }
   FOR EACH x IN o
      ? x[1]
   NEXT
   ? ValType(x), x[1], x[2]
RETURN NIL
