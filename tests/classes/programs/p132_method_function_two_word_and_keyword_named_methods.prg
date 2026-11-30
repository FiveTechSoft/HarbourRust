#include "hbclass.ch"
CREATE CLASS Mf
   VAR n INIT 1
   METHOD Run()
   METHOD Function()
   METHOD Procedure()
   METHOD Bump()
   METHOD Total()
ENDCLASS
METHOD FUNCTION Run() CLASS Mf
   ::n += 10
   RETURN Self
METHOD Function() CLASS Mf
   ::n += 100
   RETURN Self
METHOD Procedure() CLASS Mf
   ::n += 1000
   RETURN Self
METHOD PROCEDURE Bump() CLASS Mf
   ::n += 5
   RETURN
METHOD Total() CLASS Mf
   ::Run()
   ::Function()
   ::Procedure()
   ::Bump()
   RETURN ::n
FUNCTION Main()
   LOCAL o := Mf():New()
   ? o:Total(), o:Function():n
RETURN NIL
