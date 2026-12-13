PROCEDURE Main()
   LOCAL action := {|| OutStd( "bad" ) }
   LOCAL i := 0
   WHILE i < 0
      Eval( action )
   ENDDO
   IF i == 0
      OutStd( "only" )
      RETURN
   ENDIF
   Eval( action )
   RETURN
