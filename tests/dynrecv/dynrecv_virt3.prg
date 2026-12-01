#include "hbclass.ch"
CREATE CLASS Dog
   VAR n INIT 1
   ACCESS v INLINE 101
ENDCLASS
CREATE CLASS Cat
   VAR n INIT 2
   ACCESS v INLINE 202
ENDCLASS
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   ? o:v
   o := Cat():New()
   ? o:v
RETURN NIL
