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
   x := 10
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
   ::n := ::n + 1
   IF ::n <= 3
      x := ::n * 10
      RETURN .T.
   ENDIF
RETURN .F.
METHOD __enumStop() CLASS FE
   ? "stop"
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x, c, d
   BEGIN SEQUENCE
      FOR EACH x IN o
         BEGIN SEQUENCE
            IF x == 20
               BREAK(x)
            ENDIF
            ? "body", x
         RECOVER USING c
            BREAK(c + 100)
         END SEQUENCE
      NEXT
   RECOVER USING d
      ? "outer caught", d
   END SEQUENCE
   ? "done", x
RETURN NIL
