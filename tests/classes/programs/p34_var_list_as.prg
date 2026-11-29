#include "hbclass.ch"
CREATE CLASS K
   VAR a, b AS NUMERIC
   VAR NX As Numeric
   var cc as character init "q"
   VAR e1 INIT 4
   METHOD Go()
ENDCLASS
METHOD Go() CLASS K
   RETURN ::a + ::NX + ::e1
FUNCTION Main()
   LOCAL k := K():New()
   ? k:a, k:b, k:nx, k:cc, k:e1, k:Go()
RETURN NIL
