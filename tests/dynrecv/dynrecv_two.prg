#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Speak() INLINE "guau"
ENDCLASS
CREATE CLASS Cat
   METHOD Speak() INLINE "miau"
ENDCLASS
FUNCTION Show( x )
   ? x:Speak()
RETURN NIL
FUNCTION Main()
   Show( Dog():New() )
   Show( Cat():New() )
RETURN NIL
