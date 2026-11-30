#include "hbclass.ch"
CREATE CLASS Box
   VAR w INIT 2
   VAR o INIT NIL
   VAR a INIT NIL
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
   LOCAL r
   r := iif( ::w > 1, ::w * 2, 0 )
RETURN r
PROCEDURE Main()
   LOCAL b := Box():New()
   LOCAL c := Box():New()
   b:Set( 10 )
   c:Set( 6 )
   QOut( b:Get() )
   QOut( b:Peer( c ) )
RETURN
