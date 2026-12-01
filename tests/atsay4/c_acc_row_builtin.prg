#include "hbclass.ch"
CREATE CLASS TFoo
   VAR n INIT 5
   ACCESS Row INLINE ::n + 1
ENDCLASS
PROCEDURE Main()
   LOCAL o := TFoo():New()
   @ 2, 3 SAY o:Row
   ? Row(), Col()
RETURN
