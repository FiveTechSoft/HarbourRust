#include "hbclass.ch"
CREATE CLASS P
   HIDDEN: METHOD m()
   PROTECTED: VAR y INIT 4
   EXPORTED: METHOD Get()
ENDCLASS
METHOD m() CLASS P
   RETURN 1
METHOD Get() CLASS P
   RETURN ::y + ::m()
FUNCTION Main()
   LOCAL o := P():New()
   ? o:Get()
RETURN NIL
