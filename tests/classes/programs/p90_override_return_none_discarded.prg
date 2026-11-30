#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 1
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS A
   ::n++
   RETURN Self
CREATE CLASS C FROM A
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS C
   ::n += 10
   RETURN NIL
FUNCTION Main()
   LOCAL a := A():New(), c := C():New()
   a:Bump()
   c:Bump()
   ? a:n, c:n
RETURN NIL
