#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 10
ENDCLASS
CREATE CLASS A
   VAR peer
   METHOD Setup()
   METHOD Run()
ENDCLASS
METHOD Setup() CLASS A
   LOCAL t := P():New()
   ::peer := t
   RETURN Self
METHOD Run() CLASS A
   Self:peer:n += 5
   Self:peer:n := Self:peer:n * 2
   RETURN Self
FUNCTION Main()
   LOCAL a := A():New()
   a:Setup()
   a:Run()
   ? a:peer:n
RETURN NIL
