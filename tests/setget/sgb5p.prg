#include "hbclass.ch"
CREATE CLASS Q
   VAR n
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS Q
   ::n := a
RETURN Self
CREATE CLASS P
   VAR n2 INIT 0
   ACCESS v INLINE ::n2
   ASSIGN v(x) INLINE ::n2 := x + 1
ENDCLASS
FUNCTION Go( x )
   LOCAL o := P():New()
   o:v := Q():New( x )
RETURN 1
PROCEDURE Main()
   QOut( Go( 5 ) )
   QOut( Go( "s" ) )
RETURN
