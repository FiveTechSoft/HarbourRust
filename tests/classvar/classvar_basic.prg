#include "hbclass.ch"
CREATE CLASS Reg
   CLASS VAR count INIT 0
   CLASS VAR label INIT "reg"
   CLASS VAR flag INIT .F.
   CLASS VAR nothing
   VAR id INIT 0
   METHOD New()
   METHOD Show()
   METHOD Peek() INLINE ::count * 10
ENDCLASS
METHOD New() CLASS Reg
   ::count++
   ::id := ::count
RETURN Self
METHOD Show() CLASS Reg
   ::label := ::label + "!"
   ::flag := ! ::flag
   QOut( ::id, ::count, ::label, ::flag, ValType( ::nothing ), Self:count )
RETURN Self
PROCEDURE Main()
   LOCAL a := Reg():New()
   LOCAL b := Reg():New()
   LOCAL c := Reg():New()
   a:Show()
   c:Show()
   QOut( a:count, b:count, Reg():count, b:Peek() )
   a:count += 5
   b:label := "x"
   Reg():flag := .T.
   QOut( c:count, c:label, a:flag, ValType( b:nothing ) )
   b:nothing := 7
   QOut( a:nothing, Reg():nothing )
RETURN
