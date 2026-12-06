PROCEDURE Main()
   LOCAL aTag := {}, i, nSum := 0
   FOR i := 1 TO 40000
      AAdd( aTag, "e" + hb_ntos( i * 3 ) )
   NEXT
   FOR i := 1 TO Len( aTag )
      nSum := nSum + Len( aTag[ i ] )
   NEXT
   OutStd( aTag[ 7 ] + " " + aTag[ Len( aTag ) ] + " " + hb_ntos( nSum ) + hb_eol() )
   RETURN
