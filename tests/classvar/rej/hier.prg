#include "hbclass.ch"
CREATE CLASS Base
   CLASS VAR n INIT 1
   METHOD Bump() INLINE ( ::n++, Self )
ENDCLASS
CREATE CLASS Kid INHERIT Base
   VAR z INIT 0
ENDCLASS
PROCEDURE Main()
   LOCAL k := Kid():New()
   k:Bump()
   QOut( k:n, Base():n )
RETURN
