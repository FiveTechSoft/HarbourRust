#include "hbclass.ch"
CREATE CLASS A
   CLASS VAR total INIT 4
ENDCLASS
CREATE CLASS B
   CLASS VAR total INIT 9
ENDCLASS
PROCEDURE Main()
   LOCAL x := A():New()
   QOut( x:total, B():total )
RETURN
