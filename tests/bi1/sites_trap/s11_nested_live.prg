FUNCTION Id( x, y, z )
RETURN x
PROCEDURE Main()
   LOCAL a := 4294967296, b := 4294967296, c := 7, d := 11
   LOCAL arr := { 1, 2, 3 }
   QOut( c + d * c + Id( c, d, 3 ) + arr[ 2 ] * c )
   QOut( Id( c * d, arr[ 3 ] * 2, d + c * 2 ) + c * ( d + 1 ) )
   QOut( c * d + a * b )
RETURN
