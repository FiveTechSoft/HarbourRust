PROCEDURE Main()
   LOCAL fAdd := {|a, b| a + b }
   OutStd( hb_ntos( Eval( fAdd, 1, 2 ) ) + " " + Eval( fAdd, "x", "y" ) + hb_eol() )
   RETURN
