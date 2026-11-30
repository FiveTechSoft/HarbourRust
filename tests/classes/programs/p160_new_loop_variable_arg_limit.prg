#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := 3
RETURN Self
PROCEDURE Main()
   LOCAL i, s := 0, p
   FOR i := 1 TO 300000
      s += P():New( i ):n
   NEXT
   QOut( s )
RETURN
