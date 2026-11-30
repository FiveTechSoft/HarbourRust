#include "hbclass.ch"
CREATE CLASS P
   VAR v INIT 1
ENDCLASS
CREATE CLASS Box
   VAR item
   METHOD PutP()
   METHOD PutN()
   METHOD Read()
ENDCLASS
METHOD PutP() CLASS Box
   LOCAL t := P():New()
   ::item := t
   RETURN Self
METHOD PutN() CLASS Box
   ::item := 42
   RETURN Self
METHOD Read() CLASS Box
   RETURN ::item:v
FUNCTION Main()
   LOCAL x := Box():New()
   x:PutP()
   ? x:Read()
   x:PutN()
   ? x:item
RETURN NIL
