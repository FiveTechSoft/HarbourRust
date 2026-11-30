#include "hbclass.ch"
CREATE CLASS Foo
   CLASS VAR n INIT 5
   METHOD Get()
ENDCLASS
METHOD Get() CLASS Foo
RETURN ::n
FUNCTION Other()
   LOCAL message := "x"
   LOCAL access := 1
   message := message + "y"
RETURN message + Str( access, 2 )
PROCEDURE Main()
   LOCAL o := Foo():New()
   QOut( o:Get(), o:n, Other() )
RETURN
