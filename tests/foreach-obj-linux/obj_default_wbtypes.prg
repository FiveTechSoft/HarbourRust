#include "hbclass.ch"
CREATE CLASS P
   DATA f
   DATA s
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::f := 1.5
   ::s := "txt"
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      IF x:__enumindex() == 1
         x:__enumvalue(2.5)
      ELSE
         x:__enumvalue("new")
      ENDIF
   NEXT
   ? "after:", o:f, o:s
RETURN NIL
