PROCEDURE Main()
   LOCAL source := "x", dest
   source += "xy"
   dest := source
   OutErr( Len( dest ) )
   OutStd( Len( source ), Len( dest ) )
   RETURN
