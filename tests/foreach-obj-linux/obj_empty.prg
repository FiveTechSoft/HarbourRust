#include "hbclass.ch"
CREATE CLASS FE
   METHOD __enumStart(x, lDes)
   METHOD __enumSkip(x, lDes)
   METHOD __enumStop()
ENDCLASS
METHOD __enumStart(x, lDes) CLASS FE
   ? "start"
RETURN .F.
METHOD __enumSkip(x, lDes) CLASS FE
   ? "skip"
RETURN .F.
METHOD __enumStop() CLASS FE
   ? "stop"
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   x := "keepme"
   FOR EACH x IN o
      ? "body", x
   NEXT
   ? "after", x
RETURN NIL
