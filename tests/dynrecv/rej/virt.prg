#include "hbclass.ch"
CREATE CLASS Dog
   VAR n INIT 1
   ACCESS v INLINE ::n + 100
   ASSIGN v(x) INLINE ::n := x
ENDCLASS
CREATE CLASS Cat
   VAR n INIT 2
   ACCESS v INLINE ::n + 200
   ASSIGN v(x) INLINE ::n := x
ENDCLASS
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   ? o:v
   o := Cat():New()
   ? o:v
RETURN NIL
