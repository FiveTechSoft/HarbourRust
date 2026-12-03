#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
ENDCLASS
FUNCTION G()
   STATIC s_o
   IF s_o == NIL
      s_o := P():New()
   ENDIF
RETURN s_o
FUNCTION Main()
   G():n := 42
   ? G():n
RETURN NIL
