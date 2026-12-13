PROCEDURE Main()
   LOCAL source := "ab", before, after, attempts := 0
   source += "c"
   before := source
   OutStd( "prefix" )
   IF ( attempts := attempts + 2 ) == 1
      OutStd( before, attempts )
      RETURN
   ENDIF
   after := before
   OutStd( after, attempts )
   RETURN
