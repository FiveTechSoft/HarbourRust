#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ACCESS v INLINE ::n + 1
   ASSIGN v(x) INLINE ::n := x
ENDCLASS
CREATE CLASS C INHERIT P
   ACCESS v INLINE ::n + 100
ENDCLASS
FUNCTION Main()
   LOCAL o := C():New()
   o:v := 5
   ? o:v
RETURN NIL
