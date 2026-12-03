#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   Set5(@o:n)
   ? o:n
RETURN NIL
PROCEDURE Set5(v)
   v := v + 4
RETURN
