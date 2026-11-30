#include "hbclass.ch"
CREATE CLASS Cn
   VAR n INIT 1
   METHOD Twice( k )
   METHOD Thr( k )
   METHOD Go()
ENDCLASS
METHOD Twice( k ) CLASS Cn
RETURN k * 2
METHOD Thr( k ) CLASS Cn
RETURN k * 3
METHOD Go() CLASS Cn
RETURN 0
FUNCTION F( x )
RETURN x + 1
PROCEDURE Main()
   LOCAL o := Cn():New(), m := "Twice", a := { 1, 2 }, x
   ? F( o:&m( 8 ) )
   ? Max( o:&m( 3 ), 1 )
   a[ 1 ] := o:&m( 5 )
   ? a[ 1 ]
   x := o:&m( 4 ) + 1
   ? x
   IF o:&m( 1 ) == 2
      ? "yes"
   ENDIF
   ? iif( o:&m( 0 ) == 0, "z", "nz" )
   ? o:&m( o:&m( 2 ) )
RETURN
