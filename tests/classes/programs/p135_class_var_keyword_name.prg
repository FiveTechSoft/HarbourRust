#include "hbclass.ch"
CREATE CLASS P
   CLASS VAR next INIT 5
   CLASS VAR exit INIT 1
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   ? o:next
RETURN NIL
