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
   IF .T.
      LOCAL o
      o := Dog():New()
      o := Cat():New()
      ? o:Speak()
   ENDIF
   IF .T.
      LOCAL o := Dog():New()
      ? o:Speak()
      ? o:n
   ENDIF
RETURN NIL
