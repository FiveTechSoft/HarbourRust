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
   x := { 1, 2 }
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
   ::n := ::n + 1
   IF ::n == 2
      x[1] := 99
      x[2] := 88
      RETURN .T.
   ENDIF
RETURN .F.
METHOD __enumStop() CLASS FE
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   FOR EACH x IN o
      ? ValType(x), x[1], x[2]
   NEXT
RETURN NIL
