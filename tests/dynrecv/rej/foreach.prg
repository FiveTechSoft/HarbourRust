#include "hbclass.ch"
CREATE CLASS Dog
   VAR n INIT 1
   METHOD Speak() INLINE "guau"
ENDCLASS
CREATE CLASS Cat
   VAR n INIT 2
   METHOD Speak() INLINE "miau"
ENDCLASS
FUNCTION Main()
   LOCAL o, x
   FOR EACH x IN { 1, 2 }
      IF x == 1
         o := Dog():New()
      ELSE
         o := Cat():New()
      ENDIF
   NEXT
   ? o:Speak()
RETURN NIL
