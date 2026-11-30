#include "hbclass.ch"
CREATE CLASS P
   DATA a
   METHOD New()
ENDCLASS
METHOD New() CLASS P
   ::a := 1
RETURN Self
CREATE CLASS K FROM P
   DATA extra
   METHOD New()
ENDCLASS
METHOD New() CLASS K
   ::a := 1
   ::extra := 2
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x
   NEXT
RETURN NIL
