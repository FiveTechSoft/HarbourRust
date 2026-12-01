#include "hbclass.ch"
CREATE CLASS TFoo
   VAR n INIT 5
   ACCESS Row INLINE ::n + 1
   METHOD Other() INLINE 9
ENDCLASS
PROCEDURE Main()
   LOCAL o := TFoo():New()
   @ 1, 0 SAY o:n
   DevOut( "k" )
RETURN
