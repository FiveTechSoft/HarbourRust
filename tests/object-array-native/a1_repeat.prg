// A1: repeat function scope cleanup, retain reads after replacing source alias.
#include "hbclass.ch"

CLASS TA1Value
   DATA nValue INIT 17
ENDCLASS

FUNCTION ReadValue(n)
   LOCAL a := {}
   LOCAL o := TA1Value():New()
   LOCAL picked
   o:nValue := n
   AAdd(a, o)
   AAdd(a, TA1Value():New())
   o := TA1Value():New()
   picked := a[1]
RETURN Int(picked:nValue)

FUNCTION Main()
   LOCAL i
   LOCAL sum := 0
   FOR i := 1 TO 2000
      sum := sum + ReadValue(i)
   NEXT
   ? sum
RETURN NIL
