PROCEDURE Main()
   LOCAL cS := "abcdefghij", k := 3, m := 4
   LOCAL z := 0
   OutStd( "[" + SubStr( cS, k, m ) + "]" )
   OutStd( "[" + SubStr( cS, k * 4, m ) + "]" )
   OutStd( "[" + SubStr( cS, k - 5, m ) + "]" )
   OutStd( "[" + SubStr( cS, z * 2, m + 20 ) + "]" )
   OutStd( "[" + SubStr( cS, k + 20, m ) + "]" )
   OutStd( "[" + SubStr( cS, k, z ) + "]" )
   OutStd( "[" + SubStr( cS, k + 1 ) + "]" )
   OutStd( "[" + SubStr( cS, -k, m - 1 ) + "]" )
   OutStd( hb_eol() )
   RETURN
