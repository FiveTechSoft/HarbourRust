#include "hbclass.ch"
CREATE CLASS C2
   VAR n INIT 4294967296
ENDCLASS
PROCEDURE Main()
   LOCAL o := C2():New()
   LOCAL k := 4294967296
   o:n *= k
   QOut( o:n )
RETURN
