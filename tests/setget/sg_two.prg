#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   VAR m INIT 100
   ACCESS v INLINE ::n + 1
   ASSIGN v(x) INLINE ::n := x
   ACCESS w INLINE ::m + 1
   ASSIGN w(x) INLINE ::m := x
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   o:v := 9
   o:w := 49
   ? o:v, o:w, o:n, o:m
RETURN NIL
