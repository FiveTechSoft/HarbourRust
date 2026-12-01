#include "hbclass.ch"
CREATE CLASS Dog
   VAR n INIT 1
   METHOD Self2() INLINE Self
ENDCLASS
CREATE CLASS Cat
   VAR n INIT 2
   METHOD Self2() INLINE Self
ENDCLASS
FUNCTION Main()
   LOCAL o
   o := Dog():New()
   ? o:Self2():n
   o := Cat():New()
   ? o:Self2():n
RETURN NIL
