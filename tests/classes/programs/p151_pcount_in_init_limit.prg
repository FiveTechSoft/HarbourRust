#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS P
   QOut( PCount(), a )
RETURN Self
PROCEDURE Main()
   LOCAL p := P():New()
   p := P():New( 1 )
RETURN
