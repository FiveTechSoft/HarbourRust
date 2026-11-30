#include "hbclass.ch"
CREATE CLASS A
   CLASS VAR total INIT 4
   VAR total2 INIT 1
ENDCLASS
CREATE CLASS B
   VAR total INIT 7
ENDCLASS
PROCEDURE Main()
   LOCAL b := B():New()
   QOut( A():total, b:total )
RETURN
