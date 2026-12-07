#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 3
   METHOD Setn( k ) INLINE ::n := k
   METHOD Bump() INLINE ::n := ::n + 1
ENDCLASS
PROCEDURE Main()
   LOCAL o := Cnt():New()
   ? o:Setn( 7 )
   ? o:n
   ? o:Bump()
   ? o:n
RETURN
