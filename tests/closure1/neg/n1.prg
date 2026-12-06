FUNCTION Mk( nK )
   LOCAL nQ := nK + 1
   RETURN {|| nQ + 1 }
PROCEDURE Main()
   LOCAL cb := Mk( 4 )
   OutStd( hb_ntos( Eval( cb ) ) + hb_eol() )
   RETURN
