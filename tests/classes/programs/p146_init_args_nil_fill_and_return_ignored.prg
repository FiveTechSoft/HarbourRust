#include "hbclass.ch"
CLASS P
   VAR n
   VAR s
   METHOD Init( a, b )
   METHOD Show()
ENDCLASS
METHOD Init( a, b ) CLASS P
   ::n := a
   ::s := b
   QOut( "init" )
RETURN Self
METHOD Show() CLASS P
   QOut( ::n, ::s )
RETURN NIL
PROCEDURE Main()
   LOCAL o := P():New( 5, "x" )
   LOCAL q := P():New()
   LOCAL r
   o:Show()
   q:Show()
   r := P():New( 1 )
   r:Show()
   QOut( "end" )
RETURN
