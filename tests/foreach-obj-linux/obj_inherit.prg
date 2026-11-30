#include "hbclass.ch"
CREATE CLASS Base
   DATA n
   METHOD New()
   METHOD __enumStart(x, lDes)
   METHOD __enumSkip(x, lDes)
   METHOD __enumStop()
ENDCLASS
METHOD New() CLASS Base
   ::n := 0
RETURN Self
METHOD __enumStart(x, lDes) CLASS Base
   ::n := 1
   x := 100
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS Base
   ::n := ::n + 1
   IF ::n <= 3
      x := ::n * 100
      RETURN .T.
   ENDIF
RETURN .F.
METHOD __enumStop() CLASS Base
   ? "base stop"
RETURN NIL
CREATE CLASS Kid FROM Base
   METHOD Extra()
ENDCLASS
METHOD Extra() CLASS Kid
RETURN 1
FUNCTION Main()
   LOCAL b := Base():New()
   LOCAL k := Kid():New()
   LOCAL x
   FOR EACH x IN b
      ? "b", x
   NEXT
   FOR EACH x IN k
      ? "k", x
   NEXT
RETURN NIL
