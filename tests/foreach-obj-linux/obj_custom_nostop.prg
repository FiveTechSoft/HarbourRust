#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   METHOD New()
   METHOD __enumStart(x, lDes)
   METHOD __enumSkip(x, lDes)
ENDCLASS
METHOD New() CLASS P
   ::a := "A"
   ::b := "B"
RETURN Self
METHOD __enumStart(x, lDes) CLASS P
   ? "start ran, lDes =", lDes
   x := 99
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS P
   ? "skip ran"
   x := 77
RETURN .T.
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumindex(), "=>", x
      IF x:__enumindex() == 2
         EXIT
      ENDIF
   NEXT
RETURN NIL
