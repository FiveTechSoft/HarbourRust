#include "hbclass.ch"
CREATE CLASS K
   VAR n AS NUMERIC INIT "x"
ENDCLASS
FUNCTION Main()
   LOCAL k := K():New()
   ? k:n
RETURN NIL
