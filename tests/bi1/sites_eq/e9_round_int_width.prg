PROCEDURE Main()
   LOCAL a := 10000000000, r
   r := Round( a, 0 )
   ? "[" + Str( r ) + "]"
   ? "[" + Str( Round( a, 0 ) ) + "]"
   ? "[" + Str( Round( 12345, 0 ) ) + "]"
   ? "[" + Str( Round( 12345, -2 ) ) + "]"
   ? "[" + Str( Round( 1234567890123, -2 ) ) + "]"
   ? "[" + Str( Round( 1234567890123, 0 ) ) + "]"
RETURN
