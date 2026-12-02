#include "hbclass.ch"

PROCEDURE Main()
LOCAL o := Cur():New()
@ 1,1 SAY "ab"
SetPos( 8, 0 )
o:Go()
@ 3,0 SAY "cd"
SetPos( 9, 0 )
RETURN

CREATE CLASS Cur
   DATA n INIT 3
   METHOD Go()
ENDCLASS

METHOD Go() CLASS Cur
   @ 2,0 SAY "m"
RETURN
