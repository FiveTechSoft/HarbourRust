// own fixture S8: (@o):msg inside a method body
#include "hbclass.ch"
FUNCTION Main()
   LOCAL w := RFW():new()
   w:run()
   ? "after"
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
   METHOD touch()
ENDCLASS
METHOD touch() CLASS RFT
   ::hits := ::hits + 1
RETURN NIL
CREATE CLASS RFW
   METHOD run()
ENDCLASS
METHOD run() CLASS RFW
   LOCAL o := RFT():new()
   (@o):touch()
RETURN NIL
