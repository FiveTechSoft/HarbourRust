FUNCTION Mk( nK )
   RETURN {|| nK * 2 }
PROCEDURE Main()
   LOCAL cb
   OutStd( "start" + hb_eol() )
   cb := Mk( 4 )
   OutStd( hb_ntos( Eval( cb ) ) + hb_eol() )
   cb := {|| 99 }
   OutStd( hb_ntos( Eval( cb ) ) + hb_eol() )
   RETURN
