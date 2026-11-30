#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 0
ENDCLASS
CREATE CLASS Box
   VAR item
   VAR has INIT 0
   VAR cnt INIT 0
   METHOD Fill()
   METHOD Clear()
   METHOD Sum()
ENDCLASS
METHOD Fill() CLASS Box
   LOCAL t := Node():New()
   ::cnt++
   t:v := ::cnt
   ::item := t
   ::has := 1
   RETURN Self
METHOD Clear() CLASS Box
   ::item := NIL
   ::has := 0
   RETURN Self
METHOD Sum() CLASS Box
   IF ::has == 0
      RETURN -1
   ENDIF
   RETURN ::item:v
FUNCTION Main()
   LOCAL b := Box():New(), i, n := 0
   FOR i := 1 TO 300000
      b:Fill()
      n += b:Sum()
      IF i % 3 == 0
         b:Clear()
         n += b:Sum()
      ENDIF
   NEXT
   ? n
RETURN NIL
