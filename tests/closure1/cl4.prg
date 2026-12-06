FUNCTION Make( nK )
   RETURN {| z | z + nK }

PROCEDURE Main()
   LOCAL b := Make( 3 )
   OutStd( hb_ntos( Eval( b, 1 ) ) + hb_eol() )
   RETURN
