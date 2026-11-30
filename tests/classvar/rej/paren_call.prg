#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   METHOD Set()
ENDCLASS
METHOD Set() CLASS Foo
   ::n( 7 )
RETURN ::n
PROCEDURE Main()
   QOut( Foo():New():Set() )
RETURN
