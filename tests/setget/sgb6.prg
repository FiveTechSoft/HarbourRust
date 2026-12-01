#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   DATA v
   ACCESS v INLINE ::n + 1
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   ? o:v
RETURN NIL
