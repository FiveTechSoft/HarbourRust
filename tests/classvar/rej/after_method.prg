#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   METHOD Get()
ENDCLASS
METHOD Get() CLASS Foo
RETURN ::n
STATIC FUNCTION Helper()
RETURN ::n
PROCEDURE Main()
   QOut( Foo():New():Get(), Helper() )
RETURN
