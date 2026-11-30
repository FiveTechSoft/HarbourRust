#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 4
ENDCLASS
CREATE CLASS Box
   VAR a
   VAR b
   METHOD Copy()
   METHOD Live()
   METHOD Sum()
ENDCLASS
METHOD Copy() CLASS Box
   ::b := ::a
   RETURN Self
METHOD Live() CLASS Box
   LOCAL t := Node():New()
   ::b := t
   ::a := ::b
   t:v := 8
   RETURN Self
METHOD Sum() CLASS Box
   RETURN ::a:v * 100 + ::b:v
FUNCTION Main()
   LOCAL x := Box():New(), i, s := 0
   FOR i := 1 TO 20000
      x:Copy()
      x:Live()
      s += x:Sum()
   NEXT
   ? s
RETURN NIL
