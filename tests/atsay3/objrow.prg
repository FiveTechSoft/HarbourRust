#include "hbclass.ch"

PROCEDURE Main()
LOCAL o := Cur():New()
? o:Row(), o:Col()
? o:SetPos( 5 )
? o:Row()
RETURN

CREATE CLASS Cur
   DATA n INIT 3
   METHOD Row()
   METHOD Col()
   METHOD SetPos( x )
ENDCLASS

METHOD Row() CLASS Cur
RETURN ::n

METHOD Col() CLASS Cur
RETURN ::Row() + 1

METHOD SetPos( x ) CLASS Cur
   ::n := x
RETURN ::n
