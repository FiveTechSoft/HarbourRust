#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   VAR t INIT 0
   METHOD Init()
   METHOD Total()
ENDCLASS
METHOD Init() CLASS P
   ::n := 10
   ::t := ::n + 5
   RETURN Self
METHOD Total() CLASS P
   RETURN ::n + ::t
FUNCTION Main()
   LOCAL o := P():New()
   ? o:n, o:t, o:Total()
RETURN NIL
