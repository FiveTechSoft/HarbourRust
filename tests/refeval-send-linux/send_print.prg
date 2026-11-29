// own fixture S8: (@o):msg as a print item
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := RFT():new()
   ? (@o):touch()
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
   METHOD touch()
ENDCLASS
METHOD touch() CLASS RFT
   ::hits := ::hits + 1
RETURN ::hits
