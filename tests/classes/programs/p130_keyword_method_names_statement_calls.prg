#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0



   METHOD Loop()
   METHOD Exit()
   METHOD Next()
   METHOD Run()
ENDCLASS
METHOD Loop() CLASS Cnt
   ::n += 1
   RETURN Self
METHOD Exit() CLASS Cnt
   ::n += 10
   RETURN Self
METHOD Next() CLASS Cnt
   ::n += 100
   RETURN Self
METHOD Run() CLASS Cnt
   ::Loop()
   ::Exit()
   Self:Next()
   ::n := ::n + 1000
   RETURN Self
FUNCTION Main()
   LOCAL o := Cnt():New()
   o:Run()
   o:Loop()
   o:Next()
   ? o:n
RETURN NIL
