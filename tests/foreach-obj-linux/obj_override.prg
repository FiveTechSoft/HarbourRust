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
   IF ::n <= 2
      x := ::n * 100
      RETURN .T.
   ENDIF
RETURN .F.
METHOD __enumStop() CLASS Base
RETURN NIL
CREATE CLASS Kid FROM Base
   METHOD New()
   METHOD __enumStart(x, lDes)
ENDCLASS
METHOD New() CLASS Kid
   ::n := 0
RETURN Self
METHOD __enumStart(x, lDes) CLASS Kid
   ::n := 1
   x := 7
RETURN .T.
FUNCTION Main()
   LOCAL b := Kid():New()
   LOCAL x
   FOR EACH x IN b
      ? x
   NEXT
RETURN NIL
