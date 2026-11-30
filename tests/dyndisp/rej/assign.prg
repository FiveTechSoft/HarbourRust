#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
ENDCLASS
PROCEDURE Main()
   LOCAL o := Cnt():New(), m := "n"
   o:&m := 5
   ? o:n
RETURN
