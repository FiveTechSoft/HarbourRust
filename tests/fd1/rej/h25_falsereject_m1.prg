#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Put()
ENDCLASS
METHOD Put() CLASS A
   ::n := 0.5
RETURN NIL
PROCEDURE Main()
   LOCAL n, a := A():New()
   n := a:n
   n := 2
   a:Put()
   ? Left( "abcdef", n + 2 )
RETURN
