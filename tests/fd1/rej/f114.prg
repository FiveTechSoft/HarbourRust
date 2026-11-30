#include "hbclass.ch"
CREATE CLASS Box
   VAR w INIT 2
   VAR z INIT 0
   METHOD Set( x )
   METHOD Get()
   METHOD Peer( p )
ENDCLASS
METHOD Set( x ) CLASS Box
   ::w := x / 4
RETURN NIL
METHOD Peer( p ) CLASS Box
RETURN 0
METHOD Get() CLASS Box
   LOCAL i, s := 0
   FOR i := 1 TO 3
   s += ::w
   NEXT
   RETURN s
PROCEDURE Main()
   LOCAL b := Box():New()
   b:Set( 10 )
   QOut( b:Get() )
   QOut( b:z )
RETURN
