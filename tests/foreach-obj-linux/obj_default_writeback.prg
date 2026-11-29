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
   LOCAL x
   FOR EACH x IN o
      x:__enumvalue(x * 10)
      ? "in-body:", x
   NEXT
   ? "after:", o:a, o:b
RETURN NIL
