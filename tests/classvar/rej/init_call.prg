#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT Val( "3" )
ENDCLASS
PROCEDURE Main()
   LOCAL o := Foo():New()
   QOut( o:n )
RETURN
