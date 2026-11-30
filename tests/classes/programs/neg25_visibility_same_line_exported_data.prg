#include "hbclass.ch"
CREATE CLASS P
   EXPORTED: DATA x INIT 1
   EXPORTED: METHOD Get()
ENDCLASS
METHOD Get() CLASS P
   RETURN ::x
FUNCTION Main()
   LOCAL o := P():New()
   ? o:Get()
RETURN NIL
