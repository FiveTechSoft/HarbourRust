FUNCTION marker()
OutErr( "err" )
OutStd( "first" )
RETURN 5
PROCEDURE Main()
LOCAL d := 1.125
?? "start  "
QOut( d, marker(), .50 )
?? "end"
RETURN
