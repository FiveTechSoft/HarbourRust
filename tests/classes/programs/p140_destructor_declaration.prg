#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   DESTRUCTOR Bye()
ENDCLASS
PROCEDURE Bye() CLASS P
   ? "bye"
RETURN
FUNCTION Main()
   LOCAL o := P():New()
   ? "made"
   o := NIL
   ? "end"
RETURN NIL
