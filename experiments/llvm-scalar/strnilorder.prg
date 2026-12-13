PROCEDURE Main()
   LOCAL steps := 0, first := ( steps := steps + 1 ), dest, second := ( steps := steps * 10 )
   LOCAL source := "z"
   dest := source
   ? first, second, steps
   OutStd( dest )
   RETURN
