#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 10
ENDCLASS
FUNCTION Main()
   LOCAL a := P():New()
   Self:n := 3
   ? a:n
RETURN NIL
