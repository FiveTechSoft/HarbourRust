#include "hbclass.ch"
FUNCTION Peek( o )
RETURN o:h
CREATE CLASS R
   VAR a INIT 1 READONLY
   HIDDEN:
   VAR h INIT 2
   PROTECTED:
   VAR p INIT 3
   EXPORTED:
   METHOD Get()
   METHOD Hm()
ENDCLASS
METHOD Get() CLASS R
RETURN ::a + ::h + ::p
METHOD Hm() CLASS R
RETURN 0
PROCEDURE Main()
   QOut( Peek( R():New() ) )
RETURN
