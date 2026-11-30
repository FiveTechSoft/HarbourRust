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
   LOCAL o := Cn():New(), m := "Twice", x, y := 0
   FOR EACH x IN { 1, 2, 3 }
      y += o:&m( 2 )
   NEXT
   ? y
   FOR EACH x IN o:&m( 4 )
   NEXT
RETURN
