PROCEDURE Main()
   LOCAL a := { 4294967296, 4294967296 }
   LOCAL h := { "k" => 4294967296 }
   QOut( a[1] * h["k"] )
   QOut( a[1] * a[2] )
RETURN
