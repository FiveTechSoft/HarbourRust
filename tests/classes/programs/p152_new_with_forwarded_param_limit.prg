#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := a
RETURN Self
FUNCTION Go( x )
   LOCAL o := P():New( x )
RETURN o:n
PROCEDURE Main()
   QOut( Go( 5 ) )
   QOut( Go( "s" ) )
RETURN
