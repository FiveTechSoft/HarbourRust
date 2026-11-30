#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 1
   METHOD Put(k)
ENDCLASS
METHOD Put(k) CLASS A
   ::n := k + 1
   RETURN Self
CREATE CLASS C FROM A
   METHOD Put(k)
ENDCLASS
METHOD Put(k) CLASS C
   ::n := Len(k)
   RETURN Self
FUNCTION Main()
   LOCAL a := A():New(), c := C():New()
   a:Put(1)
   c:Put("abc")
   ? a:n, c:n
RETURN NIL
