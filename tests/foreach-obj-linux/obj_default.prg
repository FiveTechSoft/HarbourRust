#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   DATA c
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::a := "A"
   ::b := "B"
   ::c := "C"
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumindex(), "=>", x
   NEXT
   ? "after", x
RETURN NIL
