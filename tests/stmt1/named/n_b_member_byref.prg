#include "hbclass.ch"
CREATE CLASS TMy
   VAR n INIT 1
   METHOD M()
ENDCLASS
METHOD M() CLASS TMy
   Set5(@::n)
   ? ::n
RETURN NIL
FUNCTION Main()
   LOCAL o := TMy():New()
   o:M()
   ? "done"
RETURN NIL
PROCEDURE Set5(v)
   v := v + 4
RETURN
