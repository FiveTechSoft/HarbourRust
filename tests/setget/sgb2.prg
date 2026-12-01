#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 3
   HIDDEN:
   ACCESS v INLINE ::n + 1
   ASSIGN v(x) INLINE ::n := x
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   o:v := 10
   ? o:v
RETURN NIL
