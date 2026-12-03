#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   METHOD M()
ENDCLASS
METHOD M() CLASS P
   ? ::n
RETURN NIL
