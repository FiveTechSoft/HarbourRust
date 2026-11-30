#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   ACCESS n INLINE 9
ENDCLASS
PROCEDURE Main()
   LOCAL o := Foo():New()
   QOut( o:n )
RETURN
