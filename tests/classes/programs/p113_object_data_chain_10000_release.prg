#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 0
   VAR nxt
   METHOD Grow( d )
ENDCLASS
METHOD Grow( d ) CLASS Node
   LOCAL t
   IF d > 0
      t := Node():New()
      t:v := d
      ::nxt := t
      t:Grow( d - 1 )
   ENDIF
   RETURN Self
CREATE CLASS Holder
   VAR root
   METHOD Build()
   METHOD Drop()
ENDCLASS
METHOD Build() CLASS Holder
   LOCAL r := Node():New()
   r:Grow( 10000 )
   ::root := r
   RETURN Self
METHOD Drop() CLASS Holder
   ::root := NIL
   RETURN Self
FUNCTION Main()
   LOCAL h := Holder():New(), i
   FOR i := 1 TO 100
      h:Build()
      h:Drop()
   NEXT
   ? "ok"
RETURN NIL
