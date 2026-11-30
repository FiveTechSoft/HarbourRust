#include "hbclass.ch"
CREATE CLASS Foo
   DATA a, n
   CLASS VAR n INIT 5
ENDCLASS
PROCEDURE Main()
   LOCAL o := Foo():New()
   QOut( o:n )
RETURN
