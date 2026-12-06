PROCEDURE Main()
   LOCAL fLen := {|c| Len( c ) }
   LOCAL cW := "murcielago"
   LOCAL n := Eval( fLen, cW )
   OutStd( hb_ntos( n ) + " " + hb_ntos( Eval( fLen, cW ) ) + " " + cW + hb_eol() )
   RETURN
