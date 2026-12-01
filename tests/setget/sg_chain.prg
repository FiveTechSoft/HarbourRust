#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ACCESS v INLINE ::n + 1
   ASSIGN v(x) INLINE ::n := x
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   o:v := 9
   o:v := o:v + 1
   ? o:v, o:n
RETURN NIL
