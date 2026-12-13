PROCEDURE Main()
   LOCAL s := "a", i := 0
   s += "b"
   OutStd( "start" )
   OutErr( "open", s, "", IIf( ( i := i + 1 ) == 1, "once", "bad" ), IIf( Marker() == 7, "marked", "bad" ), 12345678901, .T., NIL, "close" )
   OutErr()
   OutStd( "end", i )
   RETURN

FUNCTION Marker()
   OutErr( "inner" )
   OutStd( "inside" )
   RETURN 7
