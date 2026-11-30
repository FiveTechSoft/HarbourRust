#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 1
   METHOD Bump()
   METHOD Go()
ENDCLASS
METHOD Bump() CLASS A
   ::n++
   RETURN
METHOD Go() CLASS A
   ::Bump()
   RETURN Self
CREATE CLASS C FROM A
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS C
   ::n += 10
   RETURN NIL
FUNCTION Main()
   LOCAL a := A():New(), c := C():New()
   a:Go()
   c:Go()
   ? a:n, c:n
RETURN NIL
