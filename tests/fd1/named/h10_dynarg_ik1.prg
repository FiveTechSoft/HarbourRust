#include "hbclass.ch"
CREATE CLASS A
   VAR n INIT 0
   METHOD Put( x )
ENDCLASS
METHOD Put( x ) CLASS A
   ::n := x
RETURN NIL
FUNCTION Half( x )
RETURN x / 2
PROCEDURE Main()
   LOCAL a := A():New(), s := "abcdefghij", i, k := 0, arr := { 10, 20, 30, 40 }, r := 0
   a:Put( 2.5 )
   FOR i := 1 TO a:n
      k := k + 1
   NEXT
   ? k
RETURN
