#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   ON ERROR Fallback
ENDCLASS
METHOD Fallback() CLASS P
   ? "fallback"
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   o:Nothing()
   ? "end"
RETURN NIL
