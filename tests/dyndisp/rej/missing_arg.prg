#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
   METHOD Add( k )
ENDCLASS
METHOD Add( k ) CLASS Cnt
   ::n += k
RETURN Self
PROCEDURE Main()
   LOCAL o := Cnt():New(), m := "Add"
   o:&m()
   ? o:n
RETURN
