#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ACCESS v INLINE ::n + 10
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   ? o:v
RETURN NIL
