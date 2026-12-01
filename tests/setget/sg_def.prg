#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 3
   ACCESS v
   ASSIGN v
   METHOD v()
   METHOD _v(x)
ENDCLASS
METHOD v() CLASS P
RETURN ::n + 7
METHOD _v(x) CLASS P
   ::n := x
RETURN NIL
FUNCTION Main()
   LOCAL o := P():New()
   o:v := 20
   ? o:v, o:n
RETURN NIL
