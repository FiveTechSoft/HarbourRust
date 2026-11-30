#include "hbclass.ch"
CREATE CLASS P
   DATA f
   DATA s
   DATA n
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::f := 1.5
   ::s := "txt"
   ::n := NIL
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumindex(), x
   NEXT
   ? "after:", o:f, o:s, o:n
RETURN NIL
