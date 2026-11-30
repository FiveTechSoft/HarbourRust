#include "hbclass.ch"
CREATE CLASS A
   CLASS VAR total INIT 4
ENDCLASS
CREATE CLASS B
   VAR other INIT 1
ENDCLASS
PROCEDURE Main()
   LOCAL y := B():New()
   QOut( A():total )
   QOut( y:total )
RETURN
