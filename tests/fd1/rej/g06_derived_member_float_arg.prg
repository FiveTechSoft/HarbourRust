#include "hbclass.ch"
CREATE CLASS D
   VAR m
   METHOD Init( a )
ENDCLASS
METHOD Init( a ) CLASS D
   ::m := a
RETURN Self
CREATE CLASS P
   VAR n
   METHOD Init( o )
ENDCLASS
METHOD Init( o ) CLASS P
   ::n := o:m + 1
RETURN Self
PROCEDURE Main()
   LOCAL d := D():New( 2.5 )
   LOCAL i, s := 0, p
   FOR i := 1 TO 3
      p := P():New( d )
      s += p:n
   NEXT
   QOut( s )
RETURN
