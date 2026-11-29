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
      b := x:__enumbase()
      ? x
   NEXT
   ? "done"
RETURN NIL
