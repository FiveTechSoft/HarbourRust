#include "hbclass.ch"
CREATE CLASS Tree
   VAR l
   VAR r
   VAR d INIT 0
   METHOD Grow( k )
ENDCLASS
METHOD Grow( k ) CLASS Tree
   LOCAL x, y
   IF k > 0
      x := Tree():New()
      y := Tree():New()
      ::l := x
      ::r := y
      x:Grow( k - 1 )
      y:Grow( k - 1 )
   ENDIF
   RETURN Self
CREATE CLASS Holder
   VAR root
   METHOD Build( k )
   METHOD Drop()
ENDCLASS
METHOD Build( k ) CLASS Holder
   LOCAL r := Tree():New()
   r:Grow( k )
   ::root := r
   RETURN Self
METHOD Drop() CLASS Holder
   ::root := NIL
   RETURN Self
FUNCTION Main()
   LOCAL h := Holder():New(), i
   FOR i := 1 TO 20
      h:Build( 12 )
      h:Drop()
   NEXT
   ? "ok"
RETURN NIL
