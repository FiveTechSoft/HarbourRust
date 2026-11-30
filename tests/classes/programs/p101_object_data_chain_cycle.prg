#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 0
   VAR peer
   METHOD Pair()
ENDCLASS
METHOD Pair() CLASS Node
   LOCAL t := Node():New()
   t:v := ::v + 1
   ::peer := t
   RETURN t
FUNCTION Main()
   LOCAL a := Node():New(), b, i
   b := a:Pair()
   ? a:peer:v, b:v
   FOR i := 1 TO 3
      b := b:Pair()
   NEXT
   ? b:v, a:peer:v
RETURN NIL
