#include "hbclass.ch"
CREATE CLASS D
   VAR m
ENDCLASS
CREATE CLASS P
   VAR o
   METHOD Put( x )
   METHOD Ret( x )
ENDCLASS
METHOD Put( x ) CLASS P
   ::o := x
RETURN Self
METHOD Ret( x ) CLASS P
RETURN x
PROCEDURE Main()
   LOCAL d := D():New()
   LOCAL p := P():New()
   LOCAL r
   d:m := 3
   p:Put( d )
   r := p:Ret( d )
   r:m := 4
   QOut( d:m, p:o:m )
RETURN
