#include "hbclass.ch"
CREATE CLASS Foo
   HIDDEN:
   CLASS VAR n INIT 5
ENDCLASS
PROCEDURE Main()
   LOCAL o := Foo():New()
   QOut( o:n )
RETURN
