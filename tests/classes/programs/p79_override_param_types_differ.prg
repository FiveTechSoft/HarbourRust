#include "hbclass.ch"
CREATE CLASS A
   VAR r INIT NIL
   METHOD Put(k)
   METHOD Fwd(k)
ENDCLASS
METHOD Fwd(k) CLASS A
   ::Put(k)
   RETURN Self
METHOD Put(k) CLASS A
   ::r := k + 100
   RETURN Self
CREATE CLASS C FROM A
   METHOD Put(k)
ENDCLASS
METHOD Put(k) CLASS C
   ::r := k + "x"
   RETURN Self
FUNCTION Main()
   LOCAL c := C():New(), a := A():New()
   a:Fwd(1)
   c:Fwd("s")
   ? a:r, c:r
RETURN NIL
