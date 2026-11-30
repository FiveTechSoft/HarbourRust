#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   METHOD Bye() DESTRUCTOR
ENDCLASS
METHOD Bye() CLASS P
   ? "bye"
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   ? "made"
   o := NIL
   ? "end"
RETURN NIL
