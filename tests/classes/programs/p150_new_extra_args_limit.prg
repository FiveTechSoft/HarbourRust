#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := a
RETURN Self
PROCEDURE Main()
   LOCAL p := P():New( 1, 2, 3 )
   QOut( p:n )
RETURN
