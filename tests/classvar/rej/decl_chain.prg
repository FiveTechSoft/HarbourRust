#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   METHOD Child()
ENDCLASS
METHOD Child() CLASS Foo
RETURN NIL
PROCEDURE Main()
   LOCAL o := Foo():New():Child()
   QOut( o:n )
RETURN
