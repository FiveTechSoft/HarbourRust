#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ACCESS v INLINE ::n + 1
   ASSIGN v(x) INLINE ::store(x)
   METHOD store(x)
ENDCLASS
METHOD store(x) CLASS P
   ::n := x * 2
RETURN NIL
FUNCTION Main()
   LOCAL o := P():New()
   o:v := 5
   ? o:v, o:n
RETURN NIL
