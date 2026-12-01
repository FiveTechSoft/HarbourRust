#include "hbclass.ch"
CREATE CLASS TFoo
   VAR n INIT 5
   MESSAGE PCol METHOD Other()
   METHOD Other() INLINE 9
ENDCLASS
PROCEDURE Main()
   LOCAL o := TFoo():New()
   @ 1, 0 SAY o:n
   DevOut( "k" )
RETURN
