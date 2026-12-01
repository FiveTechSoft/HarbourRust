#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 2
   ACCESS v METHOD getv
   METHOD getv() INLINE ::n * 10
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   ? o:v
RETURN NIL
