#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   METHOD Init() INLINE ( ::n := 10, Self )
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   ? o:n
RETURN NIL
