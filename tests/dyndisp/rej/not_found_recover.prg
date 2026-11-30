#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
   METHOD Add( k )
ENDCLASS
METHOD Add( k ) CLASS Cnt
   ::n += k
RETURN Self
PROCEDURE Main()
   LOCAL o := Cnt():New(), m := "Nope"
   BEGIN SEQUENCE WITH {|x| Break( x ) }
      o:&m( 1 )
      ? "not reached"
   RECOVER
      ? "recovered"
   END SEQUENCE
RETURN
