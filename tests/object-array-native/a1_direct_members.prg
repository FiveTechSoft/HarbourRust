// A1 optional direct indexed receiver capability.
#include "hbclass.ch"

CLASS TA1Direct
   DATA nValue INIT 42
   METHOD Get()
ENDCLASS

METHOD Get() CLASS TA1Direct
RETURN Int(::nValue)

FUNCTION Main()
   LOCAL a := {}
   AAdd(a, TA1Direct():New())
   ? Int(a[1]:nValue)
   ? a[1]:Get()
RETURN NIL
