#include "hbclass.ch"
CREATE CLASS K
   VAR d AS DATE
ENDCLASS
FUNCTION Main()
   LOCAL k := K():New()
   ? DToS( k:d )
RETURN NIL
