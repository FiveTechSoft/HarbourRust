#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Speak() INLINE "guau"
ENDCLASS
CREATE CLASS Cat
   METHOD Speak() INLINE "miau"
ENDCLASS
FUNCTION Main()
   LOCAL o
   LOCAL k := 1
   IF k > 0
      o := Dog():New()
   ELSE
      o := Cat():New()
   ENDIF
   ? o:Speak()
RETURN NIL
