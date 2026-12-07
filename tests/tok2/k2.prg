#include "hbclass.ch"
CREATE CLASS Wid
   VAR n INIT 0
   METHOD New( a, b, c )
   METHOD Show()
ENDCLASS
METHOD Wid:New( a, b, c )
   ::n := 9
   ? ValType( a ), ValType( b ), ValType( c )
RETURN Self
METHOD Wid:Show()
   ? ::n
RETURN Self
PROCEDURE Main()
   LOCAL o := Wid():New( , 5, )
   o:Show()
   o := Wid():New( , , 7 )
   o:Show()
RETURN
