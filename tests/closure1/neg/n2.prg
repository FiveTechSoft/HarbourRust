FUNCTION Mk( cS )
   RETURN {|| cS := cS + "x" }
PROCEDURE Main()
   LOCAL cb := Mk( "ab" )
   OutStd( Eval( cb ) + hb_eol() )
   RETURN
