#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 3
ENDCLASS
CREATE CLASS Box
   VAR item
   METHOD Fill()
   METHOD Get()
ENDCLASS
METHOD Fill() CLASS Box
   LOCAL t := Node():New()
   ::item := t
   RETURN Self
METHOD Get() CLASS Box
   RETURN ::item:v
FUNCTION W( b )
   ? b:Get()
RETURN NIL
FUNCTION Main()
   LOCAL b := Box():New(), th
   b:Fill()
   th := hb_threadStart( @W(), b )
   hb_threadJoin( th )
RETURN NIL
