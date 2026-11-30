FUNCTION Gf()
RETURN Round( 10, 2 )
PROCEDURE Main()
   LOCAL y := Do( "Gf" ) * 2
   QOut( y )
RETURN
