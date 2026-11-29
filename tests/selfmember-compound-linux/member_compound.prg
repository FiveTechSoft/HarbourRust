// own fixture S10: ::name op= e for +, -, * (foreach2 line 86; oracle sm1)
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
   ::value += 2
   ? ::value
   ::value -= 3
   ? ::value
   ::value *= 4
   ? ::value
RETURN NIL
