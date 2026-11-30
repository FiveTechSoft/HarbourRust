#include "hbclass.ch"
CREATE CLASS In1
   DATA x INIT 1
ENDCLASS
CREATE CLASS Out1
   DATA n INIT 0
   METHOD Get(k)
   METHOD Mk(k)
ENDCLASS
METHOD Get(k) CLASS Out1
   ::n += k
   ? "get", k
RETURN In1():New()
METHOD Mk(k) CLASS Out1
   ::n += k
   ? "mk", k
RETURN In1():New()
FUNCTION V(s)
   ? "val", s
RETURN 3
FUNCTION Main()
   LOCAL o := Out1():New()
   LOCAL q := In1():New()
   o:Mk(1):x := V("a")
   o:Get(2):x := V("b")
   o:Mk(V("c")):x := V("d")
   ? o:n
RETURN NIL
