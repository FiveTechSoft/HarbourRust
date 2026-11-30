#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
ENDCLASS
CREATE CLASS A
   VAR peer
   METHOD Setup()
   METHOD Swap()
   METHOD Run()
ENDCLASS
METHOD Setup() CLASS A
   LOCAL t := P():New()
   ::peer := t
   RETURN Self
METHOD Swap() CLASS A
   LOCAL t := P():New()
   t:n := 100
   ::peer := t
   RETURN 5
METHOD Run() CLASS A
   ::peer:n := ::peer:n + ::Swap()
   RETURN Self
FUNCTION Main()
   LOCAL a := A():New(), o
   a:Setup()
   o := a:peer
   a:Run()
   ? o:n, a:peer:n
RETURN NIL
