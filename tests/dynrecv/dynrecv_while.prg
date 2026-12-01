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
   LOCAL o, i := 0
   DO WHILE i < 2
      i++
      IF i == 1
         o := Dog():New()
      ELSE
         o := Cat():New()
      ENDIF
   ENDDO
   ? o:Speak()
RETURN NIL
