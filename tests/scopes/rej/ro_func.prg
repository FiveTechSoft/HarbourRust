#include "hbclass.ch"
CREATE CLASS R
   VAR a INIT 1 READONLY
ENDCLASS
FUNCTION Z( o )
   o:a := 3
RETURN o:a
PROCEDURE Main()
   QOut( Z( R():New() ) )
RETURN
