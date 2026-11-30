#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
ENDCLASS
PROCEDURE Main()
   LOCAL o
   QOut( o:n )
   o := Foo():New()
RETURN
