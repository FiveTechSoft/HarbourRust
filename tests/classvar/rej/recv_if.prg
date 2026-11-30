#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
ENDCLASS
PROCEDURE Main()
   LOCAL o
   IF .F.
      o := Foo():New()
   ENDIF
   QOut( o:n )
RETURN
