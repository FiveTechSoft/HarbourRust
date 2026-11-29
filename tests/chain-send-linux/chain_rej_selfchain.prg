#include "hbclass.ch"
CREATE CLASS In1
   DATA x INIT 1
ENDCLASS
CREATE CLASS Out1
   DATA n INIT 0
   METHOD Mk()
   METHOD Bad()
ENDCLASS
METHOD Mk() CLASS Out1
RETURN In1():New()
METHOD Bad() CLASS Out1
   ::n:x := 5
RETURN NIL
FUNCTION Main()
   LOCAL o := Out1():New()
   o:Bad()
RETURN NIL
