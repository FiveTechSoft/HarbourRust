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
PROCEDURE Main()
   LOCAL o := Cn():New(), b
   b := {|p, m| p:&m( 3 ) }
   ? Eval( b, o, "Twice" )
RETURN
