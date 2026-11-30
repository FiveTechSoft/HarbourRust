#include "hbclass.ch"
CREATE CLASS P
   VAR v INIT 1
ENDCLASS
CREATE CLASS Q
   VAR v INIT 2
ENDCLASS
CREATE CLASS Box
   VAR item
   METHOD PutP()
   METHOD PutQ()
   METHOD Read()
ENDCLASS
METHOD PutP() CLASS Box
   LOCAL t := P():New()
   ::item := t
   RETURN Self
METHOD PutQ() CLASS Box
   LOCAL t := Q():New()
   ::item := t
   RETURN Self
METHOD Read() CLASS Box
   RETURN ::item:v
FUNCTION Main()
   LOCAL x := Box():New()
   x:PutP()
   ? x:Read()
   x:PutQ()
   ? x:Read()
RETURN NIL
