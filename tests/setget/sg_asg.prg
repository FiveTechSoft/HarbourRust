#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ASSIGN v(x) INLINE ::n := x
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   o:v := 5
   ? o:n
RETURN NIL
