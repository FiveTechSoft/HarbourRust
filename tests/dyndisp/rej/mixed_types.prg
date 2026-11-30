#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
   METHOD Add( k )
   METHOD Total( k )
ENDCLASS
METHOD Add( k ) CLASS Cnt
   ::n += k
RETURN Self
METHOD Total( k ) CLASS Cnt
RETURN ::n + k
PROCEDURE Main()
   LOCAL o := Cnt():New(), m := "Total", r
   r := o:&m( 1 )
   ? r
RETURN
