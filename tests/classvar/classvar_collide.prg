#include "hbclass.ch"
CREATE CLASS a
   CLASS VAR b_c INIT 1
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS a
   ::b_c := ::b_c + 1
RETURN ::b_c
CREATE CLASS a_b
   CLASS VAR c INIT 100
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS a_b
   ::c := ::c + 1
RETURN ::c
PROCEDURE Main()
   LOCAL x := a():New()
   LOCAL y := a_b():New()
   QOut( x:Bump(), y:Bump(), x:b_c, y:c )
RETURN
