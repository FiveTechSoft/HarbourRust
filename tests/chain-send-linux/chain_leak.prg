#include "hbclass.ch"
CREATE CLASS In1
   DATA x INIT 1
   DATA s INIT "abc"
ENDCLASS
CREATE CLASS Out1
   DATA n INIT 0
   METHOD Mk()
ENDCLASS
METHOD Mk() CLASS Out1
   ::n := ::n + 1
RETURN In1():New()
FUNCTION Main()
   LOCAL o := Out1():New()
   LOCAL i
   FOR i := 1 TO 3000000
      o:Mk():x := i
      o:Mk():s := "chained string value"
   NEXT
   ? o:n
RETURN NIL
