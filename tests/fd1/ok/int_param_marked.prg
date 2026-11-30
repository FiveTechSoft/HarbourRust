#include "hbclass.ch"
CREATE CLASS D
   VAR m
   METHOD Init( a )
   METHOD Show()
ENDCLASS
METHOD Init( a ) CLASS D
   ::m := a
RETURN Self
METHOD Show() CLASS D
   QOut( ::m * 2 )
RETURN NIL
PROCEDURE Main()
   LOCAL a := D():New( 5 )
   LOCAL b := D():New( 2.5 )
   a:Show()
   b:Show()
RETURN
