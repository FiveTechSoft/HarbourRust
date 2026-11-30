#include "hbclass.ch"
CREATE CLASS Leaf
   VAR v INIT 1
ENDCLASS
CREATE CLASS P
   VAR n INIT 0
   VAR item
ENDCLASS
CREATE CLASS A
   VAR peer
   METHOD Setup()
   METHOD Put()
   METHOD Clear()
ENDCLASS
METHOD Setup() CLASS A
   LOCAL t := P():New()
   ::peer := t
   RETURN Self
METHOD Put() CLASS A
   LOCAL t := Leaf():New()
   ::peer:item := t
   ::peer:n += 1
   RETURN Self
METHOD Clear() CLASS A
   ::peer:item := NIL
   RETURN Self
FUNCTION Main()
   LOCAL a := A():New(), i
   a:Setup()
   FOR i := 1 TO 200000
      a:Put()
      IF i % 2 == 0
         a:Clear()
      ENDIF
   NEXT
   ? a:peer:n
RETURN NIL
