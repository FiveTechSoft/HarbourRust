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
   x := "one"
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
   ::n := ::n + 1
   IF ::n <= 3
      x := "v" + Str(::n, 1)
      RETURN .T.
   ENDIF
RETURN .F.
METHOD __enumStop() CLASS FE
   ? "stop"
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x, c
   BEGIN SEQUENCE
      FOR EACH x IN o
         IF x == "v2"
            BREAK(x)
         ENDIF
      NEXT
   RECOVER USING c
      ? "caught", c
   END SEQUENCE
   ? "x is", x
RETURN NIL
