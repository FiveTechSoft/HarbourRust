FUNCTION MakeSum()
   RETURN {| p, q | p + q * 2 }

FUNCTION MakeChoice( nWhich )
   IF nWhich > 0
      RETURN {| v | v * 3 }
   ENDIF
   RETURN {| v | v - 50 }

FUNCTION Apply2( bBlk, nVal )
   RETURN Eval( bBlk, Eval( bBlk, nVal ) )

FUNCTION Half( nIn )
   RETURN nIn - 1

FUNCTION MakeViaFn()
   RETURN {| w | Half( w ) * 10 }

FUNCTION MakeConst()
   RETURN {|| 97 }

PROCEDURE Main()
   LOCAL bS := MakeSum(), bA := MakeChoice( 1 ), bB := MakeChoice( 0 )
   LOCAL bF := MakeViaFn(), bC := MakeConst()
   OutStd( hb_ntos( Eval( bS, 4, 5 ) ) + hb_eol() )
   OutStd( hb_ntos( Eval( bA, 7 ) ) + "," + hb_ntos( Eval( bB, 7 ) ) + hb_eol() )
   OutStd( hb_ntos( Apply2( bA, 2 ) ) + "," + hb_ntos( Apply2( bB, 2 ) ) + hb_eol() )
   OutStd( hb_ntos( Eval( bF, 6 ) ) + "," + hb_ntos( Eval( bC ) ) + hb_eol() )
   OutStd( hb_ntos( Eval( MakeSum(), 1, 1 ) + Eval( MakeConst() ) ) + hb_eol() )
   RETURN
