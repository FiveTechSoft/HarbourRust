#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 0
ENDCLASS
FUNCTION Main()
   LOCAL b := {}, c := P():New()
   AAdd( b, c )
   b[1]:n := 7
   ? c:n
RETURN NIL
