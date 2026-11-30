#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 3
   VAR s INIT "ab"
   METHOD Me()
   METHOD Mk2()
ENDCLASS
METHOD Me() CLASS P
   RETURN Self
METHOD Mk2() CLASS P
   LOCAL t := P():New()
   t:n := ::n + 1
   RETURN t
FUNCTION Mk()
   RETURN P():New()
FUNCTION Main()
   LOCAL i, s := 0, a := P():New(), b := Mk(), c
   a:n := 7
   FOR i := 1 TO 300000
      b := Mk()
      b:n := i
      s += a:Me():n + a:Mk2():n + Mk():Me():n
      c := a:Me():s
   NEXT
   ? s, a:n, b:n, c
RETURN NIL
