#include "hbclass.ch"
CREATE CLASS P
   DATA a
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::a := 1
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x, b
   FOR EACH x IN o
      b := x:__enumbase()
      ? b
   NEXT
   ? "done"
RETURN NIL
