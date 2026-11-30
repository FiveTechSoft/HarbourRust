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
FUNCTION Main()
   LOCAL b := Box():New(), m
   b:Fill()
   m := hb_mutexCreate()
   hb_mutexLock( m )
   ? b:Get()
   hb_mutexUnlock( m )
RETURN NIL
