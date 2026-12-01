#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ACCESS v INLINE ::n + 1
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   o:v := 5
   ? o:n
RETURN NIL
