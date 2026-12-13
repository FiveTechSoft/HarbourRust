PROCEDURE Main()
LOCAL a := {|| OutStd( "block" ) }
Eval( a, Mark() )
RETURN

FUNCTION Mark()
OutStd( "argument" )
RETURN 0
