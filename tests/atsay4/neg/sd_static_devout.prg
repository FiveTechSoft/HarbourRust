PROCEDURE Main()
   LOCAL n := DevOut( 5 )
   ? n, Row(), Col()
   DispOut( "b" )
   @ 3, 4 SAY "c"
   ? Row(), Col()
RETURN

STATIC FUNCTION DevOut( x )
RETURN x * 2
