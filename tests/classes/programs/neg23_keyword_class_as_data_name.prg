#include "hbclass.ch"
CREATE CLASS C
   VAR class INIT 5
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS C
   ::class := ::class + 1
   RETURN Self
FUNCTION Main()
   LOCAL o := C():New()
   o:Bump()
   o:class := o:class + 10
   ? o:class
RETURN NIL
