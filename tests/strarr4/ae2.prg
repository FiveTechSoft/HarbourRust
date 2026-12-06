PROCEDURE Main()
   LOCAL aV := { 4, 8, 15, 16, 23, 42 }, nS := 0, nW := 0, nC := 0
   AEval( aV, {|n| nS := nS + n } )
   AEval( aV, {|n, k| nW := nW + n * k } )
   AEval( aV, {|n| nC++ }, 2, 3 )
   OutStd( hb_ntos( nS ) + " " + hb_ntos( nW ) + " " + hb_ntos( nC ) + hb_eol() )
   RETURN
