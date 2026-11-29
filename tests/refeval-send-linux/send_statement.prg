// own fixture S8: (@o):msg as a statement alone on a line
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := RFT():new()
   (@o):touch()
   ? "after"
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
   METHOD touch()
ENDCLASS
METHOD touch() CLASS RFT
   ::hits := ::hits + 1
RETURN NIL
