PROCEDURE Main()
   LOCAL i, k, n := 0, cTxt := Replicate( "lunes-martes-", 5000 )
   FOR i := 1 TO 300000
      k := ( i % 977 ) + 1
      n := n + Len( SubStr( cTxt, k, 7 ) ) + Asc( SubStr( cTxt, k, 1 ) )
   NEXT
   OutStd( hb_ntos( n ) + hb_eol() )
   RETURN
