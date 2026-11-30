#include "hbclass.ch"
CREATE CLASS Box
   VAR n INIT 0
   VAR m INIT 0
   METHOD Set( x )
   METHOD Bump()
ENDCLASS
METHOD Set( x ) CLASS Box
   ::n := x / 4
RETURN NIL
METHOD Bump() CLASS Box
   ::m := ::n * 2
   ::m += ::n + 1
   ::n -= 1
RETURN NIL
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   b:Bump()
   ? b:m, b:n
   b:n := b:n * 3 + 1
   ? b:n
RETURN
