#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 2
   ACCESS v METHOD getv
   ASSIGN v METHOD setv
   METHOD getv()
   METHOD setv(x)
ENDCLASS
METHOD getv() CLASS P
RETURN ::n * 10
METHOD setv(x) CLASS P
   ::n := x
RETURN NIL
FUNCTION Main()
   LOCAL o := P():New()
   o:v := 7
   ? o:v
RETURN NIL
