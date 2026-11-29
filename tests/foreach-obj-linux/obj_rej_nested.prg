#include "hbclass.ch"
CREATE CLASS FE
   METHOD __enumStart(x, lDes)
   METHOD __enumSkip(x, lDes)
   METHOD __enumStop()
ENDCLASS
METHOD __enumStart(x, lDes) CLASS FE
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
RETURN .F.
METHOD __enumStop() CLASS FE
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL p := FE():New()
   LOCAL x, y
   FOR EACH x IN o
      FOR EACH y IN p
         ? x, y
      NEXT
   NEXT
RETURN NIL
