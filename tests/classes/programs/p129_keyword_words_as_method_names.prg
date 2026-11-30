#include "hbclass.ch"
CREATE CLASS Mt
   VAR n INIT 0
   METHOD Loop()
   METHOD Exit()
   METHOD Next()
   METHOD While()
   METHOD For()
   METHOD Return()
   METHOD Local()
   METHOD Function()
   METHOD Method()
   METHOD Do()
   METHOD End()
   METHOD Case()
   METHOD Else()
   METHOD Run()
ENDCLASS
METHOD Loop() CLASS Mt
   ::n += 1
   RETURN Self
METHOD Exit() CLASS Mt
   ::n += 2
   RETURN Self
METHOD Next() CLASS Mt
   ::n += 4
   RETURN Self
METHOD While() CLASS Mt
   ::n += 8
   RETURN Self
METHOD For() CLASS Mt
   ::n += 16
   RETURN Self
METHOD Return() CLASS Mt
   RETURN ::n
METHOD Local() CLASS Mt
   ::n += 32
   RETURN Self
METHOD Function() CLASS Mt
   ::n += 64
   RETURN Self
METHOD Method() CLASS Mt
   ::n += 128
   RETURN Self
METHOD Do() CLASS Mt
   ::n += 256
   RETURN Self
METHOD End() CLASS Mt
   ::n += 512
   RETURN Self
METHOD Case() CLASS Mt
   ::n += 1024
   RETURN Self
METHOD Else() CLASS Mt
   ::n += 2048
   RETURN Self
METHOD Run() CLASS Mt
   ::Loop()
   ::Exit()
   Self:Next()
   ::While()
   ::For()
   ::Local()
   ::Function()
   ::Method()
   ::Do()
   ::End()
   ::Case()
   ::Else()
   RETURN Self
FUNCTION Main()
   LOCAL o := Mt():New()
   o:Run()
   o:Loop()
   o:Next()
   ? o:Return(), o:n
RETURN NIL
