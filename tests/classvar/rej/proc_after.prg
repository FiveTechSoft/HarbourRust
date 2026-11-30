#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   METHOD Get()
ENDCLASS
METHOD Get() CLASS Foo
RETURN ::n
PROCEDURE Other()
   LOCAL q
   QOut( q:n )
RETURN
PROCEDURE Main()
   Other()
RETURN
