PROCEDURE Main()
   LOCAL r
   r := 10 / 4
   QOut( G( r ) )
RETURN
FUNCTION G( v )
   LOCAL y := v * 2
RETURN y
