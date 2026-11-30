#include "hbclass.ch"
CREATE CLASS D
   VAR m
ENDCLASS
CREATE CLASS D2 FROM D
   VAR k
ENDCLASS
CREATE CLASS P
   VAR o
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS P
   ::o := x
RETURN Self
PROCEDURE Main()
   LOCAL d := D():New()
   LOCAL e := D2():New()
   LOCAL p := P():New()
   d:m := 1
   e:m := 2
   p:Put( d )
   QOut( p:o:m )
   p:Put( e )
   QOut( p:o:m )
RETURN
