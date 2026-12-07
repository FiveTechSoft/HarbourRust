#include "hbclass.ch"
CREATE CLASS Acc
   VAR n INIT 1
   METHOD Add( k )
   METHOD Show()
ENDCLASS
METHOD Acc:Add( k )
   ::n += k
RETURN Self
METHOD Acc:Show()
RETURN ::n
PROCEDURE Main()
   LOCAL o := Acc():New()
   o:Add( 4 )
   ? o:Show()
RETURN
