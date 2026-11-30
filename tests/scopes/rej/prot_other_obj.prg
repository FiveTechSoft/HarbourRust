#include "hbclass.ch"
CREATE CLASS P
   PROTECTED:
   VAR pro INIT 3
   EXPORTED:
   METHOD New()
ENDCLASS
METHOD New() CLASS P
RETURN Self
CREATE CLASS Q INHERIT P
   METHOD Peek( o )
ENDCLASS
METHOD Peek( o ) CLASS Q
RETURN o:pro
PROCEDURE Main()
   LOCAL p := P():New()
   LOCAL q := Q():New()
   QOut( q:Peek( p ) )
RETURN
