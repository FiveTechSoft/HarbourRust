PROCEDURE Main()
   LOCAL aT := {}, i, cOut := "", nK := 0
   FOR i := 1 TO 6
      AAdd( aT, "t" + hb_ntos( i * i ) )
   NEXT
   AEval( aT, {|c, k| cOut := cOut + Right( c, 1 ), nK := nK + k }, 3 )
   AEval( aT, {|c| OutStd( c + ";" ) }, 5, 5 )
   OutStd( cOut + " " + hb_ntos( nK ) + hb_eol() )
   RETURN
