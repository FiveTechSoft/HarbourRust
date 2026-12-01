#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 1
   ACCESS v INLINE ::n + 1
   ASSIGN v(x) INLINE ::n := x
ENDCLASS
CREATE CLASS B INHERIT A
ENDCLASS
FUNCTION Main()
   LOCAL o := B():New()
   o:v := 4
   ? o:v
RETURN NIL
