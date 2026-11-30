#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
   METHOD Show()
ENDCLASS
CREATE CLASS Q FROM P
   VAR m
   METHOD Init( a, b )
ENDCLASS
CREATE CLASS R FROM P
   VAR k
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := a
   QOut( "P init" )
RETURN Self
METHOD Show() CLASS P
   QOut( ::n )
RETURN NIL
METHOD Init( a, b ) CLASS Q
   ::m := b
   ::n := a * 2
   QOut( "Q init" )
RETURN Self
PROCEDURE Main()
   LOCAL p := P():New( 1 )
   LOCAL q := Q():New( 2, 3 )
   LOCAL r := R():New( 4 )
   p:Show()
   q:Show()
   QOut( q:m )
   r:Show()
   p:Init( 9 )
   p:Show()
RETURN
