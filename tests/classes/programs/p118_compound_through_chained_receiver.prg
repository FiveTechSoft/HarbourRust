#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 10
ENDCLASS
CREATE CLASS A
   VAR peer
   METHOD Setup()
ENDCLASS
METHOD Setup() CLASS A
   LOCAL t := P():New()
   ::peer := t
RETURN Self
FUNCTION Main()
   LOCAL a := A():New()
   a:Setup()
   a:peer:n += 5
   ? a:peer:n
RETURN NIL
