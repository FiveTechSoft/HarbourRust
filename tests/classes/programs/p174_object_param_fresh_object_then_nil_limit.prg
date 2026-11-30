#include "hbclass.ch"
CREATE CLASS D
   VAR m
ENDCLASS
CREATE CLASS P
   VAR o
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS P
   ::o := x
RETURN Self
PROCEDURE Main()
   LOCAL p := P():New()
   p:Put( D():New() )
   p:o:m := 5
   QOut( p:o:m )
   p:Put( NIL )
   QOut( p:o == NIL )
RETURN
