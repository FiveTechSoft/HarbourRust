#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Speak() INLINE "guau"
ENDCLASS
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   ? o:Speak()
   o := 5
   ? o + 1
RETURN NIL
