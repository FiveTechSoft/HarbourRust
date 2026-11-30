PROCEDURE Main()
   LOCAL a := { 3000000001, 3000000001 }
   LOCAL h := { "k" => 3000000001 }
   QOut( a[1] * h["k"] )
   QOut( a[1] * a[2] )
RETURN
