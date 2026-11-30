#include "hbclass.ch"
CREATE CLASS D
   VAR n
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS D
   ::n := a
RETURN Self
CREATE CLASS P
   VAR n
   METHOD Init( o )
ENDCLASS
METHOD Init( o ) CLASS P
   ::n := o:n + 1
RETURN Self
PROCEDURE Main()
   LOCAL d := D():New( 5 )
   LOCAL i, s := 0, p
   FOR i := 1 TO 300000
      p := P():New( d )
      s += p:n
   NEXT
   QOut( s )
RETURN
