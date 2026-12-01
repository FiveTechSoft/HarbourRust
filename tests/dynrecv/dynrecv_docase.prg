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
   DO CASE
   CASE k == 1
      o := Dog():New()
   CASE k == 2
      o := Cat():New()
   ENDCASE
   ? o:Speak()
RETURN NIL
