#include "hbclass.ch"
CREATE CLASS A
   VAR m INIT 0
   VAR n INIT 0
   METHOD Put( x )
   METHOD Get()
   METHOD Mk( o )
ENDCLASS
METHOD Put( x ) CLASS A
   ::m := x / 4
RETURN NIL
METHOD Get() CLASS A
RETURN ::m
METHOD Mk( o ) CLASS A
   ::n := o:Get() + 1
RETURN NIL
PROCEDURE Main()
   LOCAL a := A():New()
   a:Put( 10 )
   a:Mk( a )
   ? a:n * 2
RETURN
