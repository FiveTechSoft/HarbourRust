#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
CREATE CLASS B
   METHOD Cmp( v )
ENDCLASS
METHOD Cmp( v ) CLASS B
RETURN iif( v > 3, "big", "small" )
PROCEDURE Main()
   LOCAL a := A():New(), b := B():New(), blk
   a:Put( 2.5 )
   blk := {|| b:Cmp( a:n ) }
   ? b:Cmp( a:n ), Eval( blk )
RETURN
