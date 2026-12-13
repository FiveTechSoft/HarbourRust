PROCEDURE Main()
   LOCAL s := "a"
   LOCAL i := 7
   s := s + "x"
   OutStd( s + "1", " | ", s + "2", " #", i, "#" )
   OutStd( hb_eol() )
   RETURN
