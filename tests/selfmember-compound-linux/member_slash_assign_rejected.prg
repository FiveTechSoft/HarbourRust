// own fixture S10: ::name /= e stays a named rejection (decimals parked)
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := SMC():new()
   o:run()
RETURN NIL
CREATE CLASS SMC
   DATA value INIT 10
   METHOD run()
ENDCLASS
METHOD run() CLASS SMC
   ::value /= 2
RETURN NIL
