#include "hbclass.ch"
CREATE CLASS P
   VAR init
   VAR n
ENDCLASS
PROCEDURE Main()
   LOCAL p := P():New()
   p:init := 4
   QOut( p:init )
RETURN
