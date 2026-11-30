#include "hbclass.ch"
CREATE CLASS A
   METHOD Put(k)
ENDCLASS
METHOD Put(k) CLASS A
   RETURN k + 1
CREATE CLASS B
   METHOD Put(k)
ENDCLASS
METHOD Put(k) CLASS B
   RETURN k + "x"
FUNCTION Main()
   LOCAL a := A():New(), b := B():New()
   ? a:Put(1), b:Put("s")
RETURN NIL
