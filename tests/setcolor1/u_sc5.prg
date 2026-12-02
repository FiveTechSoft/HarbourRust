PROCEDURE Main()
   LOCAL c := ""
   c := "B/G"
   SetColor( c )
   ? SetColor()
   c := SetColor( c + "," + "R/W" )
   ? c, SetColor()
   ? Len( SetColor( "N" ) ), SetColor()
RETURN
