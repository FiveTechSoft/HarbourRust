#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   METHOD New()
   METHOD __enumStart(x, lDes)
ENDCLASS
METHOD New() CLASS P
   ::a := "A"
   ::b := "B"
RETURN Self
METHOD __enumStart(x, lDes) CLASS P
   ? "start ran"
   x := 99
RETURN .F.
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumindex(), "=>", x
   NEXT
   ? "end"
RETURN NIL
