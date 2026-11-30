#include "hbclass.ch"
CREATE CLASS K
EXPORT:
   VAR n AS NUMERIC
   VAR c AS CHARACTER
   VAR s AS STRING
   VAR l AS LOGICAL
   VAR m AS NUMERIC INIT 3
   VAR t AS CHARACTER INIT "x"
   VAR f AS LOGICAL INIT .T.
   VAR p, q
   METHOD Bump()
ENDCLASS
METHOD Bump() CLASS K
   ::n := ::n + ::m
   RETURN ::n
FUNCTION Main()
   LOCAL k := K():New()
   ? k:n, k:c, k:s, k:l
   ? k:m, k:p, k:t, k:f, k:n, k:l
   ? k:Bump(), k:Bump()
   k:n := 5
   k:c := "abc"
   ? k:n, k:c
RETURN NIL
