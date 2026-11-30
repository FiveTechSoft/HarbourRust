#include "hbclass.ch"
CREATE CLASS FE
   DATA n
   METHOD New()
ENDCLASS
METHOD New() CLASS FE
   ::n := 0
RETURN Self
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   FOR EACH x IN o
      ? x
   NEXT
RETURN NIL
