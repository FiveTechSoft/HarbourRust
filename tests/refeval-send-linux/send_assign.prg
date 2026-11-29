// own fixture S8: (@o):v := 5 raises at runtime (oracle f4: BASE/1005 "No exported variable")
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := RFT():new()
   (@o):hits := 5
   ? "after"
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
ENDCLASS
