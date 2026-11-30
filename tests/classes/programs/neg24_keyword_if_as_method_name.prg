#include "hbclass.ch"
CREATE CLASS C
   METHOD if()
   METHOD Twice()
ENDCLASS
METHOD if() CLASS C
   RETURN 7
METHOD Twice() CLASS C
   RETURN ::if() * 2
FUNCTION Main()
   LOCAL o := C():New()
   ? o:if(), o:Twice()
RETURN NIL
