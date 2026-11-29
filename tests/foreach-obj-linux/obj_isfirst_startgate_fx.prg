#include "hbclass.ch"
CREATE CLASS P
   DATA a
   DATA b
   DATA c
   DATA nstart
   METHOD New()
   METHOD __enumStart(x, lDes)
ENDCLASS
METHOD New() CLASS P
   ::a := "A"
   ::b := "B"
   ::c := "C"
   ::nstart := 0
RETURN Self
METHOD __enumStart(x, lDes) CLASS P
   ::nstart := ::nstart + 1
   ? "start", ::nstart
RETURN .T.
FUNCTION Main()
   LOCAL o := P():New()
   LOCAL x
   FOR EACH x IN o
      ? x:__enumindex(), x, x:__enumisfirst(), x:__enumislast()
   NEXT
RETURN NIL
