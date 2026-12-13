PROCEDURE Main()
   LOCAL emit := {|| OutStd( "a" ), OutErr( "b" ) }
   LOCAL i := 0
   OutStd( "begin" )
   WHILE i < 4
      i++
      IF i == 2
         LOOP
      ENDIF
      OutStd( "<" )
      Eval( emit )
      OutStd( ">" )
   ENDDO
   OutStd( "end" )
   RETURN
