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
   x := "a"
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
   ::n := ::n + 1
   IF ::n <= 2
      x := "b"
      RETURN .T.
   ENDIF
RETURN .F.
METHOD __enumStop() CLASS FE
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   FOR EACH x IN o
      x:__enumvalue("zzz")
      ? "after", x
   NEXT
RETURN NIL
