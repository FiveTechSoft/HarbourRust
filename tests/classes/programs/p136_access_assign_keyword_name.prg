#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ACCESS loop INLINE ::n + 1
   ASSIGN loop(x) INLINE ::n := x
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   o:loop := 9
   ? o:loop
RETURN NIL
