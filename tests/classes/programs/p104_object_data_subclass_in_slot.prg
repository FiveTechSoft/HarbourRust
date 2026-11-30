#include "hbclass.ch"
CREATE CLASS Node
   VAR v INIT 1
   METHOD Get()
ENDCLASS
METHOD Get() CLASS Node
   RETURN ::v
CREATE CLASS Sub FROM Node
   VAR w INIT 2
   METHOD Get()
ENDCLASS
METHOD Get() CLASS Sub
   RETURN ::v + ::w * 10
CREATE CLASS Box
   VAR item
   METHOD Put()
   METHOD Read()
ENDCLASS
METHOD Put() CLASS Box
   LOCAL t := Sub():New()
   ::item := t
   RETURN Self
METHOD Read() CLASS Box
   RETURN ::item:Get()
FUNCTION Main()
   LOCAL x := Box():New()
   x:Put()
   ? x:Read()
RETURN NIL
