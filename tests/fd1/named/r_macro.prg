FUNCTION Gf()
RETURN Round( 10, 2 )
PROCEDURE Main()
   LOCAL c := "Gf"
   LOCAL y := &c() * 2
   QOut( y )
RETURN
