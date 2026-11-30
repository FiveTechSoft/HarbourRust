#include "hbclass.ch"
CREATE CLASS Kw
   VAR loop INIT 1
   VAR exit INIT 2
   VAR next INIT 3
   VAR if INIT 4
   VAR else INIT 5
   VAR while INIT 6
   VAR for INIT 7
   VAR to INIT 8
   VAR step INIT 9
   VAR in INIT 10
   VAR return INIT 11
   VAR local INIT 12
   VAR function INIT 13
   VAR data INIT 14
   VAR method INIT 15
   VAR init INIT 16
   VAR self INIT 17
   VAR each INIT "e"
   VAR switch INIT "s"
   VAR do INIT 18
   VAR end INIT 19
   VAR case INIT 20
   METHOD Sum()
   METHOD Bump()
ENDCLASS
METHOD Sum() CLASS Kw
   RETURN ::loop + ::exit + ::next + ::if + ::else + ::while + ::for + ::to + ::step + ::in + ::return + ::local + ::function + ::data + ::method + ::init + ::self + ::do + ::end + ::case
METHOD Bump() CLASS Kw
   ::loop := ::loop + 100
   ::next += 1000
   ::end *= 2
   ::return := ::return - 1
   RETURN Self
FUNCTION Main()
   LOCAL o := Kw():New()
   o:Bump()
   o:exit := 50
   o:switch := o:switch + "x"
   ? o:Sum(), o:loop, o:next, o:end, o:return, o:each, o:switch
RETURN NIL
