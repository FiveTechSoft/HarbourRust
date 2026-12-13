PROCEDURE Main()
   LOCAL i := 0
   OutStd( "left" )
   WHILE i < 2
      i++
      IF i == 1
         PackText()
         OutErr( "middle" )
      ELSE
         Relay()
      ENDIF
   ENDDO
   OutStd( "right" )
   RETURN
PROCEDURE Relay()
   PackText()
   RETURN
FUNCTION PackText()
   RETURN { "", "payload" }
