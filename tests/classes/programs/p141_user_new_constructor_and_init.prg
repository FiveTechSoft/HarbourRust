#include "hbclass.ch"
CREATE CLASS P
   VAR n INIT 1
   METHOD New() CONSTRUCTOR
   METHOD Init()
   METHOD Get()
ENDCLASS
METHOD New() CLASS P
   ::n += 100
   RETURN Self
METHOD Init() CLASS P
   ::n += 1000
   RETURN Self
METHOD Get() CLASS P
   RETURN ::n
FUNCTION Main()
   LOCAL o := P():New()
   ? o:Get()
RETURN NIL
