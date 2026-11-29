#include "hbclass.ch"
CREATE CLASS P
   METHOD New()
ENDCLASS
METHOD New() CLASS P
RETURN Self
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x, n := 0
   FOR EACH x IN o
      n := n + 1
   NEXT
   ? "iters", n
RETURN NIL
