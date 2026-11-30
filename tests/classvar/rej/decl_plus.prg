#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
ENDCLASS
PROCEDURE Main()
   LOCAL o := Foo():New() + 1
   QOut( o:n )
RETURN
