PROCEDURE Main()
LOCAL unused, i := 0
IF i == 0
   OutStd( "early-int" )
   RETURN
ENDIF
unused := 45
HB_SYMBOL_UNUSED( unused )
RETURN
