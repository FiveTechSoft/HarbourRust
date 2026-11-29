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
   FOR EACH x IN o DESCEND
      ? x:__enumindex(), x, x:__enumisfirst(), x:__enumislast()
   NEXT
RETURN NIL
