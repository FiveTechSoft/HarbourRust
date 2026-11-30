#include "hbclass.ch"
CREATE CLASS K
   VAR a, b AS NUMERIC
ENDCLASS
FUNCTION Main()
   LOCAL k := K():New()
   ? k:a, k:b
RETURN NIL
