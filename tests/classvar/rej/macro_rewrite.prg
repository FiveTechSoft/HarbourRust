#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   METHOD Run()
ENDCLASS
METHOD Run() CLASS Foo
   LOCAL s := "1"
   ::n := ::n + &s
RETURN ::n
PROCEDURE Main()
   QOut( Foo():New():Run() )
RETURN
