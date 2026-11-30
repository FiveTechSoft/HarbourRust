#include "hbclass.ch"
CREATE CLASS A
   VAR s INIT ""
   VAR k INIT 1.5
   METHOD Run()
ENDCLASS
METHOD Run() CLASS A
   ::s := ::s + "x"
   ::s += "y"
   ::k := ::k * 2 + 1
   ::k -= 0.25
RETURN NIL
PROCEDURE Main()
   LOCAL a := A():New()
   a:Run()
   ? a:s, a:k
RETURN
