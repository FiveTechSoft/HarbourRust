#include "hbclass.ch"
CREATE CLASS Arr
   VAR a
   METHOD Init()
   METHOD Second()
   METHOD Pick( i )
ENDCLASS
METHOD Arr:Init()
   ::a := {}
   AAdd( ::a, 10 )
   AAdd( ::a, 20 )
   AAdd( ::a, 30 )
   ::a[2] := 99
RETURN Self
METHOD Arr:Second()
RETURN ::a[2]
METHOD Arr:Pick( i )
RETURN ::a[ i ]
PROCEDURE Main()
   LOCAL o := Arr():New()
   o:Init()
   ? o:Second()
   ? o:Pick( 3 )
RETURN
