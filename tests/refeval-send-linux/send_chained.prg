// own fixture S8: chained (@o):a:b raises at the first send (oracle f5: BASE/1004 CHILD)
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := RFT():new()
   ? (@o):child:hits
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
   DATA child
ENDCLASS
