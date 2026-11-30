#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 7
ENDCLASS
CREATE CLASS Box
   VAR a
   VAR b
   VAR has INIT 0
   METHOD Fill()
   METHOD Copy()
   METHOD Show()
ENDCLASS
METHOD Fill() CLASS Box
   LOCAL t := Node():New()
   ::a := t
   ::has := 1
   RETURN Self
METHOD Copy() CLASS Box
   ::b := ::a
   RETURN Self
METHOD Show() CLASS Box
   IF ::has == 1
      RETURN ::b:v
   ENDIF
   RETURN -1
FUNCTION Main()
   LOCAL x := Box():New(), y := Box():New()
   x:Copy()
   ? x:Show()
   y:Fill()
   y:Copy()
   ? y:Show()
RETURN NIL
