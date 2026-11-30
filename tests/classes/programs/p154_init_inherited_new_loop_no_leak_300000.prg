#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
CREATE CLASS R FROM P
   VAR k
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := 2
RETURN Self
PROCEDURE Main()
   LOCAL i, s := 0, p
   FOR i := 1 TO 300000
      p := R():New( 1 )
      s += p:n
   NEXT
   QOut( s )
RETURN
