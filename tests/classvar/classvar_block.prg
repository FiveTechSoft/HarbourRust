#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   METHOD Run()
ENDCLASS
METHOD Run() CLASS Foo
   LOCAL b := {|| ::n := ::n + 1 }
   Eval( b )
   Eval( b )
RETURN ::n
PROCEDURE Main()
   QOut( Foo():New():Run(), Foo():n )
RETURN
