#include "hbclass.ch"
CREATE CLASS Pt
   DATA k
   METHOD New(k)
ENDCLASS
METHOD New(k) CLASS Pt
   ::k := k
RETURN Self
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
   LOCAL p := Pt():New(5)
   ::n := 1
   x := p
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
RETURN .F.
METHOD __enumStop() CLASS FE
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   FOR EACH x IN o
      ? ValType(x)
   NEXT
RETURN NIL
