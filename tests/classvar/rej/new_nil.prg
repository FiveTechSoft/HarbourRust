#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   METHOD New()
ENDCLASS
METHOD New() CLASS Foo
RETURN NIL
PROCEDURE Main()
   LOCAL o := Foo():New()
   QOut( o:n )
RETURN
