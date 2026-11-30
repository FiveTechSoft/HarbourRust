#include "hbclass.ch"
CREATE CLASS P
   VAR n
   VAR init
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := a
RETURN Self
PROCEDURE Main()
   LOCAL p := P():New( 5 )
   QOut( p:n )
RETURN
