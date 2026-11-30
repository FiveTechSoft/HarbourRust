#include "hbclass.ch"
CREATE CLASS A
   CLASS VAR total INIT 4 HIDDEN
ENDCLASS
PROCEDURE Main()
   QOut( A():total )
RETURN
