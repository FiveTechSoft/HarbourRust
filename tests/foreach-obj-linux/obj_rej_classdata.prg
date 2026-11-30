#include "hbclass.ch"
CREATE CLASS P
   DATA a
   CLASSDATA c
   DATA b
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::a := 1
   ::c := 99
   ::b := 2
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumindex(), x
   NEXT
RETURN NIL
