#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ACCESS v INLINE ::n + 1
   ASSIGN v(x) INLINE ::n := x
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   x := o:v := 5
   ? x, o:v
RETURN NIL
