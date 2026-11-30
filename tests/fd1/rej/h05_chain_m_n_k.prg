#include "hbclass.ch"
CREATE CLASS A
   VAR m INIT 0
   VAR n INIT 0
   VAR k INIT 0
   METHOD Put( x )
   METHOD Chain()
   METHOD Use()
ENDCLASS
METHOD Put( x ) CLASS A
   ::m := x / 4
RETURN NIL
METHOD Chain() CLASS A
   ::n := ::m * 2
   ::k := ::n + 1
RETURN NIL
METHOD Use() CLASS A
   LOCAL r := 0
   r := ::k * 2
RETURN r
PROCEDURE Main()
   LOCAL a := A():New()
   a:Put( 10 )
   a:Chain()
   ? a:Use()
   ? a:k + 1
RETURN
