// own fixture S11 (C2): ::s += "x" on a string member (oracle mf2)
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := MFS():new()
   o:run()
RETURN NIL
CREATE CLASS MFS
   DATA s INIT "ab"
   METHOD run()
ENDCLASS
METHOD run() CLASS MFS
   ::s += "cd"
   ? ::s
RETURN NIL
