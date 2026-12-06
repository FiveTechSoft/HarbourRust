PROCEDURE Main()
   LOCAL aP := Array( 4 ), i, nL := 0
   FOR i := 1 TO 4
      aP[ i ] := Replicate( "ab", i ) + hb_ntos( i )
   NEXT
   FOR i := 1 TO Len( aP )
      nL := nL + Len( aP[ i ] )
   NEXT
   OutStd( aP[ 1 ] + "," + aP[ 4 ] + " " + hb_ntos( nL ) + " " + hb_ntos( Len( aP ) ) + hb_eol() )
   RETURN
