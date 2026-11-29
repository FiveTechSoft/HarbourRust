#include "hbclass.ch"
CREATE CLASS P
   DATA f
   DATA s
   DATA a
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::f := 1.5
   ::s := "txt"
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x, t
   FOR EACH x IN o
      IF x:__enumindex() == 1
         x:__enumvalue(2.5)
      ELSEIF x:__enumindex() == 2
         x:__enumvalue("new")
      ELSE
         x:__enumvalue({ 9 })
      ENDIF
   NEXT
   t := o:a
   ? "after:", o:f, o:s, t[1]
   FOR EACH x IN o
      ? x:__enumindex(), x
   NEXT
RETURN NIL
