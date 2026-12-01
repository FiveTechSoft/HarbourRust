#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Say( x ) INLINE "guau" + x
ENDCLASS
CREATE CLASS Cat
   METHOD Say( x ) INLINE "miau" + x
ENDCLASS
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   ? o:Say( "!" )
   o := Cat():New()
   ? o:Say( "?" )
RETURN NIL
