// own fixture S9: a valid (@o):hits := 5 must not skip the checks that follow it
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := RFT():new()
   (@o):hits := 5
   ? nosuchvar
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
ENDCLASS
