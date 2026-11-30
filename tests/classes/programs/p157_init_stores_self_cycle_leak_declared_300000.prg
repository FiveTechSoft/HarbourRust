#include "hbclass.ch"
CREATE CLASS P
   VAR n
   VAR me
   METHOD Init()
ENDCLASS
METHOD Init() CLASS P
   ::n := 1
   ::me := Self
RETURN Self
PROCEDURE Main()
   LOCAL i, s := 0, p
   FOR i := 1 TO 300000
      p := P():New()
      s += p:n
   NEXT
   QOut( s )
RETURN
