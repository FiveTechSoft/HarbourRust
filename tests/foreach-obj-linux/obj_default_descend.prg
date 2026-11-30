#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   DATA c
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::a := 10
   ::b := 20
   ::c := 30
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o DESCEND
      ? x:__enumindex(), "=>", x
   NEXT
RETURN NIL
