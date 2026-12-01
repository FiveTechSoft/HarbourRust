#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Age() INLINE 4
ENDCLASS
CREATE CLASS Cat
   METHOD Age() INLINE 7
ENDCLASS
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   ? o:Age() + 1
   o := Cat():New()
   ? o:Age() + 1
RETURN NIL
