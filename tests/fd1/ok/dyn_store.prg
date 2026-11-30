#include "hbclass.ch"
CREATE CLASS D
   VAR m
   METHOD Init( a )
   METHOD Twice()
ENDCLASS
METHOD Init( a ) CLASS D
   ::m := a
RETURN Self
METHOD Twice() CLASS D
RETURN ::m * 2
PROCEDURE Main()
   QOut( D():New( 5 ):Twice() )
RETURN
