#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
   VAR k INIT 3
   METHOD Bump()
   METHOD Twice()
   METHOD Mix()
ENDCLASS
METHOD Bump() CLASS Cnt
   ::n++
   ::n += 2
   ::k := ::k * 2 - 1
RETURN Self
METHOD Twice() CLASS Cnt
RETURN ::n * 2
METHOD Mix() CLASS Cnt
RETURN ::n + ::k
PROCEDURE Main()
   LOCAL c := Cnt():New()
   c:Bump()
   c:Bump()
   QOut( c:Twice(), c:Mix() )
RETURN
