#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   METHOD OnError()
ENDCLASS
METHOD OnError() CLASS P
   ? "onerror"
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   o:Nothing()
   ? "end"
RETURN NIL
