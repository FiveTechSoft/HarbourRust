#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 0
ENDCLASS
CREATE CLASS Box
   VAR a
   VAR b
   METHOD Set1()
   METHOD Alias()
   METHOD Reassign()
   METHOD Sum()
ENDCLASS
METHOD Set1() CLASS Box
   LOCAL t := Node():New()
   t:v := 5
   ::a := t
   RETURN Self
METHOD Alias() CLASS Box
   LOCAL t
   ::b := ::a
   t := ::b
   t:v := t:v + 10
   RETURN Self
METHOD Reassign() CLASS Box
   LOCAL t := Node():New()
   t:v := 100
   ::a := t
   RETURN Self
METHOD Sum() CLASS Box
   RETURN ::a:v * 1000 + ::b:v
FUNCTION Main()
   LOCAL x := Box():New(), i
   x:Set1()
   x:Alias()
   ? x:Sum()
   FOR i := 1 TO 1000
      x:Reassign()
      x:Alias()
   NEXT
   ? x:Sum()
RETURN NIL
