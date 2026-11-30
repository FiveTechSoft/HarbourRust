#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
   METHOD Add( k )
ENDCLASS
METHOD Add( k ) CLASS Cnt
   ::n += k
RETURN Self
PROCEDURE Main()
   LOCAL o := Cnt():New(), m := 5
   o:&m( 1 )
   ? o:n
RETURN
