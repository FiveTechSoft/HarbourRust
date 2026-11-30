#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init()
ENDCLASS
METHOD Init() CLASS P
   ::n := 7
RETURN NIL
PROCEDURE Main()
   LOCAL p := P():New()
   LOCAL i, s := 0
   FOR i := 1 TO 300000
      p := P():New()
      s += p:n
   NEXT
   QOut( s )
RETURN
