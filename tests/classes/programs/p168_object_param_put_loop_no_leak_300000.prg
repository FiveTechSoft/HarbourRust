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
   LOCAL i, s := 0, d
   FOR i := 1 TO 300000
      d := D():New()
      d:m := i
      p:Put( d )
      s += p:o:m
   NEXT
   QOut( s )
RETURN
