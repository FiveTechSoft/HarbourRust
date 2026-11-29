#include "hbclass.ch"
CREATE CLASS A
   METHOD Get()
   METHOD Show()
ENDCLASS
METHOD Get() CLASS A
   RETURN 7
METHOD Show() CLASS A
   LOCAL v := ::Get()
   ? v
   RETURN Self
CREATE CLASS C FROM A
   METHOD Get()
ENDCLASS
METHOD Get() CLASS C
   RETURN "text"
FUNCTION Main()
   LOCAL c := C():New(), a := A():New()
   a:Show()
   c:Show()
RETURN NIL
