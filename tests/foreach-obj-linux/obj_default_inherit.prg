#include "hbclass.ch"
CREATE CLASS B
   DATA p
   DATA q
   METHOD New()
ENDCLASS
METHOD New() CLASS B
   ::p := "P"
   ::q := "Q"
RETURN Self
CREATE CLASS K FROM B
   DATA r
   METHOD New()
ENDCLASS
METHOD New() CLASS K
   ::p := "P"
   ::q := "Q"
   ::r := "R"
RETURN Self
FUNCTION Main()
   LOCAL o := K():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumindex(), "=>", x
   NEXT
RETURN NIL
