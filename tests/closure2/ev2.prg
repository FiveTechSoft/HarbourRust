PROCEDURE Main()
   LOCAL fPad := {|c, n| Len( c ) + n }
   LOCAL cW := "palabra"
   OutStd( hb_ntos( Eval( fPad, "ab", 10 ) ) + " " + hb_ntos( Eval( fPad, cW, 3 ) ) + hb_eol() )
   OutStd( hb_ntos( Eval( {|s| Len( s ) * 2 }, "xyz" ) ) + hb_eol() )
   RETURN
