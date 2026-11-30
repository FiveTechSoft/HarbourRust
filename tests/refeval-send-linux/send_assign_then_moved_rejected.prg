// own fixture S9: a valid (@o):hits := 5 must not skip the moved-value check after it
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := RFT():new()
   LOCAL s := "abc"
   LOCAL t := s
   (@o):hits := 5
   ? s
RETURN NIL
CREATE CLASS RFT
   DATA hits INIT 0
ENDCLASS
