PROCEDURE Main()
LOCAL unused, i := 0
IF i == 0
   OutStd( "early" )
   RETURN
ENDIF
unused := "unreached"
HB_SYMBOL_UNUSED( unused )
RETURN
