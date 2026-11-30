#include "hbclass.ch"
CREATE CLASS Inner
   VAR loop INIT 1
   VAR next INIT 2
   METHOD Exit()
   METHOD Me()
ENDCLASS
METHOD Exit() CLASS Inner
   RETURN ::loop + ::next
METHOD Me() CLASS Inner
   RETURN Self
CREATE CLASS Outer
   VAR in
   VAR for INIT 7
   METHOD Setup()
   METHOD Run()
ENDCLASS
METHOD Setup() CLASS Outer
   LOCAL t := Inner():New()
   ::in := t
   RETURN Self
METHOD Run() CLASS Outer
   ::in:loop := ::in:loop + 10
   ::in:next += 100
   Self:in:loop := 5
   RETURN ::in:Exit() + ::for
FUNCTION Main()
   LOCAL a := Outer():New(), x
   a:Setup()
   x := a:Run()
   a:in:next := a:in:next + 1000
   ? x, a:in:loop, a:in:next, a:in:Exit(), a:in:Me():loop
RETURN NIL
