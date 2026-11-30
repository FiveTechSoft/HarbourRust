#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   METHOD New()
   METHOD __enumStop()
ENDCLASS
METHOD New() CLASS P
   ::a := 1
   ::b := 2
RETURN Self
METHOD __enumStop() CLASS P
   ? "stop ran"
RETURN NIL
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   x := "keep"
   BEGIN SEQUENCE
      FOR EACH x IN o
         ? x
         BREAK
      NEXT
   RECOVER
      ? "recovered"
   END SEQUENCE
   ? "after", x
RETURN NIL
