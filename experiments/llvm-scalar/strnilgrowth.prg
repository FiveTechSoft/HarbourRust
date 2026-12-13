PROCEDURE Main()
   LOCAL source := "ab", i, first, last
   first := source
   FOR i := 1 TO 12
      first += first
   NEXT
   last := first
   FOR i := 1 TO 5
      last += last
   NEXT
   OutStd( source, first, last )
   RETURN
