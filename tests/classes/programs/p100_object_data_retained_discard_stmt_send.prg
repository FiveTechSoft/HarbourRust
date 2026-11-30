#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 0
   VAR nxt
   METHOD Link()
ENDCLASS
METHOD Link() CLASS Node
   LOCAL t := Node():New()
   t:v := ::v + 1
   ::nxt := t
   RETURN t
FUNCTION Main()
   LOCAL a := Node():New(), i, s := 0
   FOR i := 1 TO 200000
      a:Link()
      s += a:nxt:v
   NEXT
   ? s, a:nxt:v
RETURN NIL
