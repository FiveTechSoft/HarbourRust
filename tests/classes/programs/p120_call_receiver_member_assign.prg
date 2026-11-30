#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 0
ENDCLASS
FUNCTION Mk()
   LOCAL t := P():New()
RETURN t
FUNCTION Main()
   LOCAL a := P():New()
   Mk():n := 5
   ? a:n
RETURN NIL
