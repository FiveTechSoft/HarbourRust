#include "hbclass.ch"
CREATE CLASS C2
   VAR n INIT 3000000001
ENDCLASS
PROCEDURE Main()
   LOCAL o := C2():New()
   LOCAL k := 3000000001
   o:n *= k
   QOut( o:n )
RETURN
