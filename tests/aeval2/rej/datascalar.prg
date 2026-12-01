#include "hbclass.ch"
CREATE CLASS Box
   VAR a INIT 0
ENDCLASS
FUNCTION Main()
   LOCAL o := Box():New()
   LOCAL a := {1, 2}
   AEval(o:a, {|x| QOut(x)})
RETURN NIL
