#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := 1
RETURN NIL
PROCEDURE Main()
   LOCAL i, s := 0, p
   FOR i := 1 TO 300000
      p := P():New( "ab" )
      s += p:n
   NEXT
   QOut( s )
RETURN
