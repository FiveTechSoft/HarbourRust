#include "hbclass.ch"
CREATE CLASS Box
   VAR v INIT 1
   METHOD Val( x ) SETGET
ENDCLASS
METHOD Val( x ) CLASS Box
   IF x != NIL
      ::v := x * 2
   ENDIF
RETURN ::v
PROCEDURE Main()
   LOCAL o := Box():New()
   ? o:Val
   o:Val := 5
   ? o:Val
   ? o:v
   ? 14
   ? o:v
RETURN
