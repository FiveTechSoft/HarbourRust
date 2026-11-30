#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 1
   METHOD Me()
ENDCLASS
METHOD Me() CLASS A
   RETURN Self
CREATE CLASS C FROM A
   VAR k INIT 5
   METHOD Me()
ENDCLASS
METHOD Me() CLASS C
   RETURN Self
FUNCTION Main()
   LOCAL a := A():New(), c := C():New()
   ? a:Me():n, c:Me():n
RETURN NIL
