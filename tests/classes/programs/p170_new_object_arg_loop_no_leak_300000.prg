#include "hbclass.ch"
CREATE CLASS D
   VAR m
ENDCLASS
CREATE CLASS P
   VAR o
   METHOD Init( x )
ENDCLASS
METHOD Init( x ) CLASS P
   ::o := x
RETURN Self
PROCEDURE Main()
   LOCAL d := D():New()
   LOCAL i, s := 0, p
   d:m := 2
   FOR i := 1 TO 300000
      p := P():New( d )
      s += p:o:m
   NEXT
   QOut( s )
RETURN
