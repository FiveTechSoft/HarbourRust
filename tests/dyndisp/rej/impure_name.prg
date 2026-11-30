#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
   METHOD Add( k )
ENDCLASS
METHOD Add( k ) CLASS Cnt
   ::n += k
RETURN Self
FUNCTION Pick()
RETURN "Add"
PROCEDURE Main()
   LOCAL o := Cnt():New()
   o:&( Pick() )( 1 )
   ? o:n
RETURN
