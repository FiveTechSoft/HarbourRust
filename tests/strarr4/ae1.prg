PROCEDURE Main()
   LOCAL aN := { "sol", "luna", "marte" }, cAll := "", nLen := 0
   AEval( aN, {|c| cAll := cAll + c + "/" } )
   AEval( aN, {|c| nLen := nLen + Len( c ) } )
   OutStd( cAll + " " + hb_ntos( nLen ) + hb_eol() )
   RETURN
