#include "hbclass.ch"
CREATE CLASS P
   DATA a
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::a := 1
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumbase()
   NEXT
RETURN NIL
