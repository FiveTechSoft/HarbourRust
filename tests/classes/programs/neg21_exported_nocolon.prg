#include "hbclass.ch"
CREATE CLASS K
   EXPORTED
   VAR e1 INIT 4
ENDCLASS
FUNCTION Main()
   ? K():New():e1
RETURN NIL
