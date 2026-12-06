PROCEDURE Main()
   LOCAL cLong := "gr+/b,n/w*,bg/r,w+/rb,12/3,i,u/n,x/g"
   LOCAL cOld := ""

   ColorSelect( 1 )
   cOld := Set( 15, cLong )
   ? "old:", cOld
   ? "now:", Set( 15 )
   ? "same:", SetColor() == Set( 15 )
   Set( 15, "7/0,,,,x/x" )
   ? "after short:", SetColor()
   ColorSelect( 0 )
   SetColor( "B+/N*, , ,15/9" )
   ? "blank slots:", SetColor()
   SetColor( "r / g" )
   ? "spaces:", SetColor()
   ? "dbl slash prev:", SetColor( "g//r" )
   ? "dbl slash now:", SetColor()
RETURN
