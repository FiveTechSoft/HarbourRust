// own probe: two classes both closed with END CLASS
#include "hbclass.ch"
FUNCTION Main()
   LOCAL a := ECA():new(), b := ECB():new()
   ? a:tag(), b:tag()
RETURN NIL

CREATE CLASS ECA
   METHOD tag()
END CLASS

METHOD tag() CLASS ECA
RETURN "A"

CREATE CLASS ECB
   METHOD tag()
END CLASS

METHOD tag() CLASS ECB
RETURN "B"
