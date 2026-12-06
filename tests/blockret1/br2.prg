FUNCTION Fresh()
   RETURN {| a | a + 1 }

FUNCTION Cond()
   RETURN {| a, b | a > b }

PROCEDURE Main()
   LOCAL bOne := Fresh(), bTwo := Fresh(), bGt := Cond()
   LOCAL i, nAcc := 0
   FOR i := 1 TO 5
      nAcc := nAcc + Eval( bOne, i ) * Eval( bTwo, i )
   NEXT
   OutStd( hb_ntos( nAcc ) + hb_eol() )
   IF Eval( bGt, 3, 2 ) .AND. ! Eval( bGt, 2, 3 )
      OutStd( "ordered" + hb_eol() )
   ENDIF
   RETURN
