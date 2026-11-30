// own fixture S9: a valid (@o):hits := 5 must not skip the type-mismatch check after it
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := RFT():new()
   LOCAL x := 1
   (@o):hits := 5
   x := "abc"
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
ENDCLASS
