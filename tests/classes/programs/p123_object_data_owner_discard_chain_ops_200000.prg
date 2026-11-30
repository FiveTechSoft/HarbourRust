#include "hbclass.ch"
CREATE CLASS Q
   VAR n INIT 1
ENDCLASS
CREATE CLASS P
   VAR n INIT 10
   VAR s INIT "a"
   VAR q
   METHOD Setup()
ENDCLASS
METHOD Setup() CLASS P
   LOCAL t := Q():New()
   ::q := t
   RETURN Self
CREATE CLASS A
   VAR peer
   METHOD Setup()
   METHOD Run()
ENDCLASS
METHOD Setup() CLASS A
   LOCAL t := P():New()
   t:Setup()
   ::peer := t
   RETURN Self
METHOD Run() CLASS A
   ::peer:n += 5
   ::peer:n *= 2
   ::peer:q:n := ::peer:n
   ::peer:n -= 1
   Self:peer:q:n := ::peer:n + 1
   RETURN Self
FUNCTION Main()
   LOCAL i, t := 0, b
   FOR i := 1 TO 200000
      b := A():New()
      b:Setup()
      b:Run()
      t += b:peer:n + b:peer:q:n
   NEXT
   ? t
RETURN NIL
