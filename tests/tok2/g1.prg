#include "hbclass.ch"
CREATE CLASS Grid
   VAR a
   METHOD Init()
   METHOD Get( i, j )
ENDCLASS
METHOD Grid:Init()
   LOCAL r1 := {}, r2 := {}
   AAdd( r1, 1 )
   AAdd( r1, 2 )
   AAdd( r2, 3 )
   AAdd( r2, 4 )
   ::a := {}
   AAdd( ::a, r1 )
   AAdd( ::a, r2 )
   ::a[2][1] := 30
   ::a[1,2] := 20
RETURN Self
METHOD Grid:Get( i, j )
RETURN ::a[ i ][ j ]
PROCEDURE Main()
   LOCAL o := Grid():New()
   o:Init()
   ? o:Get( 1, 1 ), o:Get( 1, 2 ), o:Get( 2, 1 ), o:Get( 2, 2 )
RETURN
