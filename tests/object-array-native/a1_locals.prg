// A1: homogeneous object array; fresh + borrowed insertion, aliases and growth.
#include "hbclass.ch"

CLASS TA1Item
   DATA nValue INIT 11
   METHOD Get()
ENDCLASS

METHOD Get() CLASS TA1Item
RETURN Int( ::nValue )

FUNCTION Main()
   LOCAL a := {}
   LOCAL o := TA1Item():New()
   LOCAL picked
   LOCAL i
   ? Len(a)
   o:nValue := 7
   AAdd(a, o)
   AAdd(a, TA1Item():New())
   AAdd(a, o)
   FOR i := 4 TO 9
      AAdd(a, TA1Item():New())
   NEXT
   ? Len(a)
   picked := a[1]
   ? picked:Get()
   picked:nValue := 19
   o := TA1Item():New()
   picked := a[3]
   ? picked:Get()
   picked := a[2]
   ? picked:Get()
   picked := a[9]
   ? picked:Get()
   picked := a[1]
   ? picked:Get()
RETURN NIL
