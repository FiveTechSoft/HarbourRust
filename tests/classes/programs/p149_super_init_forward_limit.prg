#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
CREATE CLASS Q FROM P
   VAR m
   METHOD Init( a, b )
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := a
RETURN Self
METHOD Init( a, b ) CLASS Q
   ::Super:Init( a )
   ::m := b
RETURN Self
PROCEDURE Main()
   LOCAL q := Q():New( 2, 3 )
   QOut( q:n, q:m )
RETURN
