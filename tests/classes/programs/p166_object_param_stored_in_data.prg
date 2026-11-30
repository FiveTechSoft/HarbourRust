#include "hbclass.ch"
CREATE CLASS D
   VAR m
ENDCLASS
CREATE CLASS P
   VAR o
   METHOD Put( x )
   METHOD Get()
ENDCLASS
METHOD Put( x ) CLASS P
   ::o := x
RETURN Self
METHOD Get() CLASS P
RETURN ::o
PROCEDURE Main()
   LOCAL d := D():New()
   LOCAL p := P():New()
   d:m := 5
   p:Put( d )
   d:m := 6
   QOut( p:o:m )
   QOut( p:Get():m )
RETURN
