#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 2
   ACCESS v(x) INLINE ::n * x
ENDCLASS
FUNCTION Main()
   ? P():New():v( 7 )
RETURN NIL
