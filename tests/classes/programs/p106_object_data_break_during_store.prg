#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 3
ENDCLASS
CREATE CLASS Box
   VAR item
   METHOD Make( z )
   METHOD Put( z )
   METHOD Read()
ENDCLASS
METHOD Make( z ) CLASS Box
   LOCAL t := Node():New()
   IF z == 0
      Break( 1 )
   ENDIF
   t:v := 10 / z
   RETURN t
METHOD Put( z ) CLASS Box
   LOCAL r
   r := ::Make( z )
   ::item := r
   RETURN Self
METHOD Read() CLASS Box
   RETURN ::item:v
FUNCTION Main()
   LOCAL x := Box():New(), i, s := 0
   x:Put( 2 )
   FOR i := 1 TO 1000
      BEGIN SEQUENCE
         x:Put( 0 )
      RECOVER
         s++
      END SEQUENCE
      x:Put( 5 )
   NEXT
   ? s, x:Read()
RETURN NIL
