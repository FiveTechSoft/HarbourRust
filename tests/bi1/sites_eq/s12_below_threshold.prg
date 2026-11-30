PROCEDURE Main()
   LOCAL a := 4294967296
   LOCAL b := 2097152
   LOCAL c := 3
   QOut( a * b )
   QOut( a * 2097151 )
   QOut( c * 3000000000 )
   QOut( -a * b )
RETURN
