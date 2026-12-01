#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Speak() INLINE "guau"
ENDCLASS
CREATE CLASS Cat
   METHOD Speak() INLINE "miau"
ENDCLASS
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   o := Cat():New()
   o := NIL
   ? "nil-ok"
   o := Dog():New()
   ? o:Speak()
RETURN NIL
