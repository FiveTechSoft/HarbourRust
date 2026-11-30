#include "hbclass.ch"
CREATE CLASS B
   VAR n INIT 100
ENDCLASS
FUNCTION Rebind( o )
   o := B():New()
   o:n := 7
RETURN 5
FUNCTION Main()
   LOCAL a := B():New()
   a:n += Rebind( @a )
   ? a:n
RETURN NIL
