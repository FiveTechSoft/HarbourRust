#include "hbclass.ch"

PROCEDURE Main()
LOCAL o := Cur():New()
@ 2,1 SAY o:Row()
?? Row(), Col()
RETURN

CREATE CLASS Cur
   DATA n INIT 3
   METHOD Row()
ENDCLASS

METHOD Row() CLASS Cur
RETURN ::n
