PROCEDURE Main()
   LOCAL fSame := {|a, b| a == b }
   OutStd( iif( Eval( fSame, "uno", "uno" ), "igual", "distinto" ) + " " + iif( Eval( fSame, "uno", "dos" ), "igual", "distinto" ) + hb_eol() )
   RETURN
