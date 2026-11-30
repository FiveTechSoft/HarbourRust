#include "hbclass.ch"
CREATE CLASS R
   VAR a INIT 1 READONLY
ENDCLASS
PROCEDURE Main()
   LOCAL r := R():New()
   r:a := 9
RETURN
