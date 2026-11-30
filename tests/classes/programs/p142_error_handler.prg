#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   METHOD Handler()
   ERROR HANDLER Handler
ENDCLASS
METHOD Handler() CLASS P
   ? "handler", __GetMessage()
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   o:Nothing()
   ? "end"
RETURN NIL
