PROCEDURE Main()
   LOCAL fLen := {|c| Len( c ) }
   OutStd( hb_ntos( Eval( fLen, "abc" ) ) + " " + hb_ntos( Eval( fLen, 5 ) ) + hb_eol() )
   RETURN
