PROCEDURE Main()
   LOCAL o := ""
   ? SetColor()
   o := SetColor( "W/B" )
   ? o
   ? SetColor()
   SetColor( "R/G,W/N" )
   ? SetColor()
   SetColor( "" )
   ? SetColor()
   ? ValType( SetColor() ), Len( SetColor() )
   ? SetColor( "R/G" ), SetColor( "" ), SetColor()
RETURN
