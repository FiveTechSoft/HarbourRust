#include "hbclass.ch"
CREATE CLASS P
   PROTECTED:
   VAR pro INIT 3
ENDCLASS
PROCEDURE Main()
   LOCAL o := P():New()
   QOut( o:pro )
RETURN
