#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::a := 1
   ::b := 2
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x, b
   FOR EACH x IN o
      b := x:__enumbase()
   NEXT
   FOR EACH x IN o
      ? x
   NEXT
   ? "done"
RETURN NIL
