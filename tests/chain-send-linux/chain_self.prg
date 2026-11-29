#include "hbclass.ch"
CREATE CLASS Out1
   DATA n INIT 0
   DATA s INIT "abc"
   METHOD Me()
ENDCLASS
METHOD Me() CLASS Out1
RETURN Self
FUNCTION Main()
   LOCAL o := Out1():New()
   LOCAL i
   FOR i := 1 TO 1000000
      o:Me():n := i
      o:Me():s := "str" + Str(i % 10, 1)
   NEXT
   ? o:n, o:s
   o:Me():Me():n := 7
   ? o:n
RETURN NIL
