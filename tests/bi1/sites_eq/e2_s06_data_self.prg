#include "hbclass.ch"
CREATE CLASS C1
   VAR n INIT 3000000001
   METHOD Sq()
ENDCLASS
METHOD Sq() CLASS C1
   LOCAL k := 3000000001
RETURN ::n * k
PROCEDURE Main()
   LOCAL o := C1():New()
   QOut( o:Sq() )
RETURN
