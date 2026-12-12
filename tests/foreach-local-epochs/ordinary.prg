#include "hbclass.ch"
PROCEDURE Main()
   LOCAL item := One():New()
   ? item:Pick()
   item := Two():New()
   ? item:Pick()
   RETURN
CREATE CLASS One
   METHOD Pick()
ENDCLASS
METHOD Pick() CLASS One
   RETURN 17
CREATE CLASS Two
   METHOD Pick()
ENDCLASS
METHOD Pick() CLASS Two
   RETURN 29
