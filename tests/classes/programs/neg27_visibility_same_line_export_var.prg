#include "hbclass.ch"
CREATE CLASS P
   EXPORT: VAR y INIT 4
   EXPORT: DATA z INIT 5
   EXPORT: METHOD Get()
ENDCLASS
METHOD Get() CLASS P
   RETURN ::y + ::z
FUNCTION Main()
   LOCAL o := P():New()
   ? o:Get()
RETURN NIL
