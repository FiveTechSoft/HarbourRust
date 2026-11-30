#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
   METHOD Add( k )
   METHOD Twice( k )
   METHOD Me()
   METHOD Go()
ENDCLASS
METHOD Add( k ) CLASS Cnt
   ::n += k
RETURN Self
METHOD Twice( k ) CLASS Cnt
RETURN k * 2
METHOD Me() CLASS Cnt
RETURN Self
METHOD Go() CLASS Cnt
   LOCAL m := "Twice"
   ? ::&m( 4 )
   ? Self:&m( 5 )
RETURN Self
PROCEDURE Main()
   Cnt():New():Go()
RETURN
