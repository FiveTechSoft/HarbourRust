FUNCTION Ticker( nStart )
   RETURN {|| nStart++ }
FUNCTION Stepper( nAcc )
   RETURN {|| nAcc := nAcc + 3 }
PROCEDURE Main()
   LOCAL t1 := Ticker( 5 )
   LOCAL t2 := Ticker( 50 )
   LOCAL st := Stepper( 1 )
   OutStd( hb_ntos( Eval( t1 ) ) + " " + hb_ntos( Eval( t1 ) ) + " " + hb_ntos( Eval( t2 ) ) + " " + hb_ntos( Eval( st ) ) + " " + hb_ntos( Eval( st ) ) + hb_eol() )
   RETURN
