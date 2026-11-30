#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
CREATE CLASS Q FROM P
   VAR m
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := a
RETURN Self
PROCEDURE Main()
   LOCAL q := Q():New( 5 )
   LOCAL r := Q():New()
   QOut( q:n, r:n )
RETURN
