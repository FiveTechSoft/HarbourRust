#include "hbclass.ch"
CREATE CLASS Box
   DATA n INIT 3
   METHOD Memory(k)
ENDCLASS
METHOD Memory(k) CLASS Box
RETURN ::n + k
FUNCTION Main()
   LOCAL o := Box():New()
   ? o:Memory(4), Memory(1003)
RETURN NIL
