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
   LOCAL o, k := 2
   SWITCH k
   CASE 1
      o := Dog():New()
      EXIT
   CASE 2
      o := Cat():New()
      EXIT
   OTHERWISE
      o := Dog():New()
   ENDSWITCH
   ? o:Speak()
RETURN NIL
