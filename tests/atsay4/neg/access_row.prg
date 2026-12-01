#include "hbclass.ch"
CREATE CLASS TFoo
   VAR n INIT 5
   ACCESS Row() INLINE ::n + 1
   ASSIGN Col( x ) INLINE ::n := x
   MESSAGE PCol() METHOD Other()
   METHOD Other() INLINE 9
ENDCLASS
PROCEDURE Main()
   LOCAL o := TFoo():New()
   @ 1, 0 SAY o:Row
   o:Col := 3
   ? o:n, o:PCol(), Row()
   DevOut( "k" )
RETURN
