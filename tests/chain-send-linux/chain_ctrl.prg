#include "hbclass.ch"
CREATE CLASS In1
   DATA x INIT 1
   DATA s INIT "a"
ENDCLASS
CREATE CLASS Out1
   DATA n INIT 0
   METHOD Mk(k)
   METHOD Dyn()
ENDCLASS
METHOD Mk(k) CLASS Out1
   ::n += k
   ? "mk", k
RETURN In1():New()
METHOD Dyn() CLASS Out1
RETURN 5
FUNCTION V(s)
   ? "val", s
RETURN 3
FUNCTION Main()
   LOCAL o := Out1():New()
   LOCAL i
   FOR i := 1 TO 2
      IF i == 1
         o:Mk(i):x := V("if")
      ELSE
         o:Mk(i):s := "str"
      ENDIF
   NEXT
   DO WHILE o:n < 6
      o:Mk(3):x := 1
   ENDDO
   ? o:n
RETURN NIL
