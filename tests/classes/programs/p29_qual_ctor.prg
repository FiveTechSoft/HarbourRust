#include "hbclass.ch"
CREATE CLASS A
   VAR x INIT 5
   METHOD Get()
ENDCLASS
METHOD Get() CLASS A
   RETURN "A" + Str( ::x, 2 )
CREATE CLASS C FROM A
   METHOD New()
   METHOD Get()
ENDCLASS
METHOD New() CLASS C
   ::x := 7
   ? ::A:Get()
   RETURN Self
METHOD Get() CLASS C
   RETURN "C"
FUNCTION Main()
   LOCAL o := C():New()
   ? o:Get()
RETURN NIL
