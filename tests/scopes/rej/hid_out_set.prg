#include "hbclass.ch"
CREATE CLASS P
   HIDDEN:
   VAR hid INIT 2
ENDCLASS
PROCEDURE Main()
   LOCAL o := P():New()
   o:hid := 3
RETURN
