FUNCTION AddTo( nBase )
   RETURN {|| nBase + 5 }
FUNCTION Greet( cName )
   RETURN {|| Len( cName ) * 10 }
PROCEDURE Main()
   LOCAL fA := AddTo( 30 )
   LOCAL fB := AddTo( 100 )
   LOCAL fG := Greet( "mar" )
   OutStd( hb_ntos( Eval( fA ) ) + " " + hb_ntos( Eval( fB ) ) + " " + hb_ntos( Eval( fG ) ) + hb_eol() )
   RETURN
