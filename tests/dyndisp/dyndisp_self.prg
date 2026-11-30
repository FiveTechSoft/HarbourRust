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
   LOCAL m := "Thr"
   ? Self:&m( 5 )
RETURN 0
PROCEDURE Main()
   LOCAL o := Cn():New()
   o:Go()
RETURN
