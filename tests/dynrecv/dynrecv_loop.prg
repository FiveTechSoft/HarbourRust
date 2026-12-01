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
   LOCAL i
   LOCAL o
   o := Dog():New()
   FOR i := 1 TO 300000
      o := Cat():New()
   NEXT
   ? o:Speak()
RETURN NIL
