#include "hbclass.ch"
CREATE CLASS FE
   DATA n
   DATA f
   METHOD New()
   METHOD __enumStart(x, lDes)
   METHOD __enumSkip(x, lDes)
   METHOD __enumStop()
ENDCLASS
METHOD New() CLASS FE
   ::n := 0
   ::f := 3.75
RETURN Self
METHOD __enumStart(x, lDes) CLASS FE
   ::n := 1
   x := 1.5
RETURN .T.
METHOD __enumSkip(x, lDes) CLASS FE
   ::n := ::n + 1
   DO CASE
   CASE ::n == 2
      x := 2.25
   CASE ::n == 3
      x := ::f
   CASE ::n == 4
      x := .T.
   CASE ::n == 5
      x := -0.5
   CASE ::n == 6
      x := 42
   CASE ::n == 7
      x := 7
   CASE ::n == 8
      x := ::f * 2
   CASE ::n == 9
      x := ::f
   OTHERWISE
      RETURN .F.
   ENDCASE
RETURN .T.
METHOD __enumStop() CLASS FE
RETURN NIL
FUNCTION Main()
   LOCAL o := FE():New()
   LOCAL x
   FOR EACH x IN o
      ? ValType(x), x
   NEXT
RETURN NIL
