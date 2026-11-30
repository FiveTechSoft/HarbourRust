#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   METHOD Init()
ENDCLASS
METHOD Init() CLASS P
   ::n := 10
   RETURN Self
CREATE CLASS Q INHERIT P
   VAR m INIT 2
ENDCLASS
FUNCTION Main()
   LOCAL o := Q():New()
   ? o:n, o:m
RETURN NIL
