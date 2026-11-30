PROCEDURE Main()
   LOCAL a := 2147483647
   LOCAL b := 2147483647
   LOCAL c := -2147483648
   QOut( a * b )
   QOut( c * c )
   QOut( c * a )
RETURN
