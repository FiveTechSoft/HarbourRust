#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Pass(k)
   METHOD Setup(k)
   METHOD M1(k)
   METHOD M2(k)
   METHOD M3(k)
ENDCLASS
METHOD Pass(k) CLASS A
   ::Setup(k)
   RETURN Self
METHOD Setup(k) CLASS A
   ::n := k
   RETURN Self
METHOD M1(k) CLASS A
   ::M2(k + 1)
   RETURN Self
METHOD M2(k) CLASS A
   ::M3(k * 2)
   RETURN Self
METHOD M3(k) CLASS A
   ::n := ::n + k
   RETURN Self
CREATE CLASS B FROM A
   METHOD Setup(k)
ENDCLASS
METHOD Setup(k) CLASS B
   ::n := k + 1000
   RETURN Self
FUNCTION Main()
   LOCAL a := A():New(), b := B():New()
   a:Pass(7)
   b:Pass(7)
   ? a:n, b:n
   a:M1(1)
   b:M1(1)
   ? a:n, b:n
RETURN NIL
