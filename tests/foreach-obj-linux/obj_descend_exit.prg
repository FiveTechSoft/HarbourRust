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
   ? "start", lDes
   ::n := 1
   x := ::n
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
   ? "skip"
   ::n := ::n + 1
   IF ::n <= 4
      x := ::n
      RETURN .T.
   ENDIF
RETURN .F.
METHOD __enumStop() CLASS FE
   ? "stop"
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   x := "keepme"
   FOR EACH x IN o DESCEND
      ? "body", x
      IF x == 1
         LOOP
      ENDIF
      IF x == 3
         EXIT
      ENDIF
   NEXT
   ? "after", x
RETURN NIL
