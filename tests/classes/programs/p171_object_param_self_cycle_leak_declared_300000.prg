#include "hbclass.ch"
CREATE CLASS P
   VAR o
   VAR n
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS P
   ::o := x
RETURN Self
PROCEDURE Main()
   LOCAL p
   LOCAL i, s := 0
   FOR i := 1 TO 300000
      p := P():New()
      p:n := i
      p:Put( p )
      s += p:o:n
   NEXT
   QOut( s )
RETURN
