#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD Init( a )
ENDCLASS
CREATE CLASS Q FROM P
   VAR m
   METHOD New( a ) CONSTRUCTOR
ENDCLASS
METHOD Init( a ) CLASS P
   ::n := a
   QOut( "P init" )
RETURN Self
METHOD New( a ) CLASS Q
   ::Super:New( a )
   ::m := 7
RETURN Self
PROCEDURE Main()
   LOCAL q := Q():New( 5 )
   QOut( q:n, q:m )
RETURN
