#include "hbclass.ch"
CREATE CLASS TH
   PROTECTED:
   VAR s INIT 5
   EXPORTED:
   METHOD Get()
ENDCLASS
METHOD Get() CLASS TH
RETURN ::s
PROCEDURE Main()
   QOut( TH():New():Get() )
RETURN
