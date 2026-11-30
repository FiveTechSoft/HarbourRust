#include "hbclass.ch"
CREATE CLASS P
   VAR s INIT "abc"
ENDCLASS
FUNCTION Main()
   LOCAL p := P():New()
   ? Len(p:s)
RETURN NIL
