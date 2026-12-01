#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ACCESS v INLINE ::n + 1
   ASSIGN v(x) INLINE ::n := x
   METHOD bump()
ENDCLASS
METHOD bump() CLASS P
   ::v := ::v + 1
RETURN NIL
FUNCTION Main()
   LOCAL o := P():New()
   o:bump()
   ? o:v, o:n
RETURN NIL
