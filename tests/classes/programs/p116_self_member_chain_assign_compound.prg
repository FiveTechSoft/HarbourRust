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
   VAR n INIT 10
   VAR peer
   METHOD Setup()
   METHOD Run()
   METHOD Deep()
ENDCLASS
METHOD Setup() CLASS A
   LOCAL t := P():New()
   t:Setup()
   ::peer := t
RETURN Self
METHOD Run() CLASS A
   ::peer:n += 5
   ::peer:n *= 2
   ::peer:n -= 1
   ::n := 1
   ::n := 1
RETURN Self
METHOD Deep() CLASS A
   ::peer:q:n := 77
   Self:peer:q:n := 80
RETURN Self
FUNCTION Main()
   LOCAL a := A():New()
   LOCAL i := 0
   LOCAL t := 0
   a:Setup()
   a:n += 5
   a:n *= 2
   a:Run()
   a:Deep()
   ? a:n, a:peer:n, a:peer:s, a:peer:q:n
   FOR i := 1 TO 200000
      a:Run()
      a:peer:n := 10
      t += a:peer:n
   NEXT
   ? t
RETURN NIL
