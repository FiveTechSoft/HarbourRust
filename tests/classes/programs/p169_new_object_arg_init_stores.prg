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
   LOCAL p
   d:m := 8
   p := P():New( d )
   d:m := 9
   QOut( p:o:m )
RETURN
