#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 1
   METHOD Run()
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS A
   ::n++
   RETURN Self
METHOD Run() CLASS A
   Self:n := 5
   Self:Bump()
   Self:n += 2
   RETURN Self
FUNCTION Main()
   LOCAL a := A():New()
   a:Run()
   ? a:n
RETURN NIL
