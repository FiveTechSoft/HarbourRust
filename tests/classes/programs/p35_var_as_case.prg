#include "hbclass.ch"
CREATE CLASS K
   var cc as character init "q"
   VAR NX As Numeric
ENDCLASS
FUNCTION Main()
   LOCAL k := K():New()
   ? k:cc, k:NX
RETURN NIL
