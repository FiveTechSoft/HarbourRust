#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 9
ENDCLASS
CREATE CLASS Box
   VAR a
   VAR b
   METHOD Fill()
   METHOD DropA()
   METHOD ReadB()
ENDCLASS
METHOD Fill() CLASS Box
   LOCAL t := Node():New()
   ::a := t
   ::b := ::a
   RETURN Self
METHOD DropA() CLASS Box
   ::a := NIL
   RETURN Self
METHOD ReadB() CLASS Box
   RETURN ::b:v
FUNCTION Main()
   LOCAL x := Box():New(), i, s := 0
   FOR i := 1 TO 1000
      x:Fill()
      x:DropA()
      s += x:ReadB()
   NEXT
   ? s
RETURN NIL
