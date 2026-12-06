PROCEDURE Main()
   LOCAL fLen := {|c| Len( c ) }
   OutStd( hb_ntos( Eval( fLen, "tres" ) ) + " " + hb_ntos( Eval( fLen, "" ) ) + " " + hb_ntos( Eval( fLen, "once letras" ) ) + hb_eol() )
   RETURN
