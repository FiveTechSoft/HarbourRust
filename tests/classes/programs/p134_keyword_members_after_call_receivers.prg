#include "hbclass.ch"
CREATE CLASS P
   VAR end INIT 3
   VAR loop INIT 4
   METHOD Me()
   METHOD Next()
ENDCLASS
METHOD Me() CLASS P
   RETURN Self
METHOD Next() CLASS P
   ::loop := ::loop + 1
   RETURN Self
FUNCTION Main()
   LOCAL o := P():New(), s := 0
   s += o:Me():end + o:Me():Me():loop
   o:Me():Next()
   o:Next():Next()
   s += o:Next():loop
   ? s, o:loop
RETURN NIL
