#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Speak() INLINE "guau"
ENDCLASS
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   ? o:Speak()
   o := NIL
   ? "nil-ok"
RETURN NIL
