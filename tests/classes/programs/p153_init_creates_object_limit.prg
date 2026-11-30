#include "hbclass.ch"
CREATE CLASS L
   VAR v
   METHOD Init( x )
ENDCLASS
METHOD Init( x ) CLASS L
   ::v := x
RETURN Self
CREATE CLASS P
   VAR o
   VAR t
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS P
   ::o := L():New( a )
   ::t := a + 1
RETURN Self
PROCEDURE Main()
   LOCAL p := P():New( 5 )
   QOut( p:o:v, p:t )
RETURN
