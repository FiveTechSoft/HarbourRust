#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
ENDCLASS
PROCEDURE Main()
   LOCAL o := Foo():New()
   LOCAL b := {| o | o:n }
   QOut( Eval( b, 7 ) )
RETURN
