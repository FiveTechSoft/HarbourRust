#include "hbclass.ch"
CREATE CLASS TFoo
   VAR n INIT 5
   ASSIGN Col( x ) INLINE ::n := x
   METHOD Other() INLINE 9
ENDCLASS
PROCEDURE Main()
   LOCAL o := TFoo():New()
   @ 1, 0 SAY o:n
   DevOut( "k" )
RETURN
