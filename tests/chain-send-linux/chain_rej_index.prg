#include "hbclass.ch"
CREATE CLASS In1
   DATA x INIT 1
   DATA s INIT "a"
ENDCLASS
CREATE CLASS Out1
   DATA n INIT 0
   METHOD Mk(k)
   METHOD Dyn()
ENDCLASS
METHOD Mk(k) CLASS Out1
   ::n += k
   ? "mk", k
RETURN In1():New()
METHOD Dyn() CLASS Out1
RETURN 5
FUNCTION V(s)
   ? "val", s
RETURN 3
FUNCTION Main()
   LOCAL o := Out1():New()
   o:Mk(1):x[1] := 5
RETURN NIL
