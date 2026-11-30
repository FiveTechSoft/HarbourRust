#include "hbclass.ch"
CREATE CLASS P
   VAR n
   METHOD New( a ) CONSTRUCTOR
ENDCLASS
CREATE CLASS Q FROM P
   VAR m
   METHOD Init( a )
ENDCLASS
METHOD New( a ) CLASS P
   ::n := a
RETURN Self
METHOD Init( a ) CLASS Q
   ::m := a
RETURN Self
PROCEDURE Main()
   LOCAL q := Q():New( 5 )
   QOut( q:n, q:m )
RETURN
