// own fixture S8: (@o):msg inside an IF
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := RFT():new(), l := .T.
   IF l
      (@o):touch()
   ENDIF
   ? "after"
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
   METHOD touch()
ENDCLASS
METHOD touch() CLASS RFT
   ::hits := ::hits + 1
RETURN NIL
