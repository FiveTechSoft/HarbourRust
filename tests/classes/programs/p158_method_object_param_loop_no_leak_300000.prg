#include "hbclass.ch"
CREATE CLASS D
   VAR m
ENDCLASS
CREATE CLASS P
   VAR n
   METHOD Init()
   METHOD Take( o )
ENDCLASS
METHOD Init() CLASS P
RETURN Self
METHOD Take( o ) CLASS P
   ::n := o:m + 1
RETURN Self
PROCEDURE Main()
   LOCAL d := D():New()
   LOCAL i, s := 0, p
   d:m := 5
   FOR i := 1 TO 300000
      p := P():New()
      p:Take( d )
      s += p:n
   NEXT
   QOut( s )
RETURN
