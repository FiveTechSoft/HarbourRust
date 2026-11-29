#include "hbclass.ch"
CREATE CLASS Acc
   DATA total INIT 0
   METHOD Add(n)
   METHOD Pick(k)
ENDCLASS
METHOD Add(n) CLASS Acc
   ::total := ::total + n
RETURN ::total
METHOD Pick(k) CLASS Acc
RETURN Vals(k)[2] + ::total
FUNCTION Vals(k)
   LOCAL a := {}
   AAdd(a, k)
   AAdd(a, k * 10)
RETURN a
FUNCTION Main()
   LOCAL o := Acc():New()
   o:Add(5)
   ? o:Pick(3)
   ? Vals(4)[1] + Memory(1003), Memory(1004) + Vals(2)[2]
   ? o:Add(Vals(7)[2])
RETURN NIL
