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
FUNCTION MakeArr()
   LOCAL d := { 9, 8 }
RETURN d
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x, t
   FOR EACH x IN o
      IF x:__enumindex() == 2
         x:__enumvalue(MakeArr())
      ENDIF
   NEXT
   FOR EACH x IN o
      ? x:__enumindex(), x
   NEXT
   t := o:b
   ? "after:", o:a, t[1], t[2]
RETURN NIL
