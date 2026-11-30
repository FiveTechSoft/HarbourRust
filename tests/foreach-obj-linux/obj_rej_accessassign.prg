#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   ACCESS b INLINE 222
   ASSIGN b(v) INLINE NIL
   DATA c
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::a := 1
   ::b := 2
   ::c := 3
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumindex(), x
   NEXT
   ? "wb:"
   FOR EACH x IN o
      x:__enumvalue(9)
   NEXT
   ? o:a, o:b, o:c
RETURN NIL
