#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Speak() INLINE "guau"
ENDCLASS
CREATE CLASS Puppy INHERIT Dog
   METHOD Speak() INLINE "yip"
ENDCLASS
FUNCTION Show( x )
   ? x:Speak()
RETURN NIL
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   Show( o )
   o := Puppy():New()
   Show( o )
RETURN NIL
